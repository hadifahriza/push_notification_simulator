import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/constants.dart';
import '../core/errors.dart';
import '../core/json_utils.dart';
import '../core/strings.dart';
import '../features/notification_form/domain/models/notification_enums.dart';
import '../features/notification_form/domain/models/notification_request.dart';
import 'image_loader.dart';
import 'notification_service.dart';

/// Handles notification actions that run in a background isolate.
///
/// Actions that do not open the app (dismiss, custom, inline reply, progress
/// cancel) are delivered here. The response is forwarded to the main isolate
/// through [IsolateNameServer], where [LocalNotificationService] turns it
/// into a [NotificationInteraction]. If the app process is not running, the
/// event is dropped.
@pragma('vm:entry-point')
void onBackgroundNotificationResponse(NotificationResponse response) {
  IsolateNameServer.lookupPortByName(
    NotificationIds.actionPortName,
  )?.send(LocalNotificationService.encodeResponse(response));
}

/// A [NotificationService] backed by `flutter_local_notifications`.
///
/// Shows real system notifications on Android and iOS without a server.
/// See `docs/architecture.md` for the design.
class LocalNotificationService implements NotificationService {
  /// Creates the service.
  ///
  /// [plugin] and [imageLoader] can be replaced in tests.
  LocalNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    ImageLoader? imageLoader,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _imageLoader = imageLoader ?? HttpImageLoader();

  final FlutterLocalNotificationsPlugin _plugin;
  final ImageLoader _imageLoader;
  final StreamController<NotificationInteraction> _interactions =
      StreamController<NotificationInteraction>.broadcast();

  /// Platform IDs per notification UUID. Grouped notifications use several.
  final Map<String, List<int>> _platformIds = {};
  int _nextPlatformId = 1;

  /// Runtime iOS categories, oldest first.
  final LinkedHashMap<String, DarwinNotificationCategory> _darwinCategories =
      LinkedHashMap();

  ReceivePort? _actionPort;
  bool _initialized = false;
  bool _askedExactAlarm = false;

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();

    final port = ReceivePort();
    IsolateNameServer.removePortNameMapping(NotificationIds.actionPortName);
    IsolateNameServer.registerPortWithName(
      port.sendPort,
      NotificationIds.actionPortName,
    );
    port.listen((message) {
      if (message is Map) {
        _emit(Map<String, Object?>.from(message), launchedApp: false);
      }
    });
    _actionPort = port;

    await _initializePlugin();
    await _createAndroidChannels();
    _initialized = true;
  }

  Future<void> _initializePlugin() async {
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          // Permission is requested explicitly by requestPermission().
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            _progressCategory,
            ..._darwinCategories.values,
          ],
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _emit(encodeResponse(response), launchedApp: false),
      onDidReceiveBackgroundNotificationResponse:
          onBackgroundNotificationResponse,
    );
  }

  static final DarwinNotificationCategory _progressCategory =
      DarwinNotificationCategory(
        NotificationIds.progressCategory,
        actions: [
          DarwinNotificationAction.plain(
            NotificationIds.cancelProgressAction,
            Strings.cancelAction,
            options: {DarwinNotificationActionOption.destructive},
          ),
        ],
      );

  Future<void> _createAndroidChannels() async {
    final android = _android;
    if (android == null) return;
    for (final priority in NotificationPriority.values) {
      for (final sound in [true, false]) {
        await android.createNotificationChannel(
          AndroidNotificationChannel(
            _channelId(priority, sound),
            Strings.channelName(priority.label, sound),
            description: Strings.channelDescription(priority.label, sound),
            importance: _importance(priority),
            playSound: sound,
          ),
        );
      }
    }
  }

  @override
  Future<void> dispose() async {
    IsolateNameServer.removePortNameMapping(NotificationIds.actionPortName);
    _actionPort?.close();
    _actionPort = null;
    await _interactions.close();
    _initialized = false;
  }

  // ---------------------------------------------------------------------------
  // Permissions
  // ---------------------------------------------------------------------------

  @override
  Future<bool> requestPermission() async {
    if (_isIOS) {
      return await _ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    if (_isAndroid) {
      return (await Permission.notification.request()).isGranted;
    }
    return false;
  }

  @override
  Future<bool> isPermissionGranted() async {
    if (_isIOS) {
      return (await _ios?.checkPermissions())?.isEnabled ?? false;
    }
    if (_isAndroid) {
      return Permission.notification.isGranted;
    }
    return false;
  }

  @override
  Future<bool> openSettings() async {
    final opened = await _plugin.openAppNotificationSettings();
    return opened ?? await openAppSettings();
  }

  // ---------------------------------------------------------------------------
  // Interactions
  // ---------------------------------------------------------------------------

  @override
  Stream<NotificationInteraction> get interactions => _interactions.stream;

  @override
  Future<NotificationInteraction?> getLaunchInteraction() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    if (details?.didNotificationLaunchApp != true || response == null) {
      return null;
    }
    return decodeInteraction(encodeResponse(response), launchedApp: true);
  }

  void _emit(Map<String, Object?> message, {required bool launchedApp}) {
    final interaction = decodeInteraction(message, launchedApp: launchedApp);
    if (interaction != null && !_interactions.isClosed) {
      _interactions.add(interaction);
    }
  }

  /// Converts [response] into a map that can be sent between isolates.
  static Map<String, Object?> encodeResponse(NotificationResponse response) {
    return <String, Object?>{
      'actionId': response.actionId,
      'input': response.input,
      'payload': response.payload,
    };
  }

  /// Converts a message produced by [encodeResponse] into an interaction.
  ///
  /// Returns `null` when the payload does not identify a notification
  /// created by this app.
  @visibleForTesting
  static NotificationInteraction? decodeInteraction(
    Map<String, Object?> message, {
    required bool launchedApp,
  }) {
    final rawPayload = message['payload'];
    final payload = rawPayload is String
        ? JsonUtils.tryParseObject(rawPayload)
        : null;
    final id = payload?[NotificationIds.payloadIdKey];
    if (payload == null || id is! String) return null;

    final actionId = message['actionId'] as String?;
    if (actionId == null || actionId.isEmpty) {
      return NotificationTapped(
        notificationId: id,
        payload: payload,
        launchedApp: launchedApp,
      );
    }
    return switch (actionId) {
      NotificationIds.inlineReplyAction => NotificationReplied(
        notificationId: id,
        text: (message['input'] as String?) ?? '',
        payload: payload,
        launchedApp: launchedApp,
      ),
      NotificationIds.cancelProgressAction => ProgressCancelRequested(
        notificationId: id,
        payload: payload,
        launchedApp: launchedApp,
      ),
      _ => NotificationActionPressed(
        notificationId: id,
        actionId: actionId,
        payload: payload,
        launchedApp: launchedApp,
      ),
    };
  }

  // ---------------------------------------------------------------------------
  // Showing and scheduling
  // ---------------------------------------------------------------------------

  @override
  Future<DeliveryReport> show(NotificationRequest request) async {
    _ensureInitialized();
    try {
      final prepared = await _prepare(request);
      await _post(request, prepared, (id, title, body, details) {
        return _plugin.show(
          id: id,
          title: title,
          body: body,
          notificationDetails: details,
          payload: prepared.payload,
        );
      });
      return DeliveryReport(warnings: prepared.warnings);
    } on NotificationException {
      rethrow;
    } on Object catch (error) {
      throw NotificationException(error.toString(), cause: error);
    }
  }

  @override
  Future<DeliveryReport> schedule(NotificationRequest request) async {
    _ensureInitialized();
    final scheduledAt = request.scheduledAt;
    if (scheduledAt == null) return show(request);
    try {
      final exact = await _canScheduleExactly();
      final prepared = await _prepare(request);
      // An absolute instant: the device time zone name is not needed.
      final date = tz.TZDateTime.from(scheduledAt, tz.UTC);
      await _post(request, prepared, (id, title, body, details) {
        return _plugin.zonedSchedule(
          id: id,
          scheduledDate: date,
          notificationDetails: details,
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          title: title,
          body: body,
          payload: prepared.payload,
        );
      });
      return DeliveryReport(warnings: prepared.warnings, exact: exact);
    } on NotificationException {
      rethrow;
    } on Object catch (error) {
      throw NotificationException(error.toString(), cause: error);
    }
  }

  Future<bool> _canScheduleExactly() async {
    final android = _android;
    if (!_isAndroid || android == null) return true;
    var allowed = await android.canScheduleExactNotifications() ?? false;
    if (!allowed && !_askedExactAlarm) {
      _askedExactAlarm = true;
      allowed = (await Permission.scheduleExactAlarm.request()).isGranted;
    }
    return allowed;
  }

  /// Downloads the image, registers iOS categories and builds the payload.
  Future<_PreparedNotification> _prepare(NotificationRequest request) async {
    final ids = _allocateIds(request);
    final warnings = <String>[];

    Uint8List? imageBytes;
    String? attachmentPath;
    final imageUrl = request.effectiveImageUrl;
    if (imageUrl != null) {
      try {
        imageBytes = await _imageLoader.load(imageUrl);
        if (_isIOS) {
          attachmentPath = await _writeAttachment(
            imageUrl,
            imageBytes,
            ids.first,
          );
        }
      } on NotificationException catch (error) {
        warnings.add(Strings.eventImageFailed(error.message));
        imageBytes = null;
      } on FileSystemException catch (error) {
        warnings.add(Strings.eventImageFailed(error.message));
      }
    }

    String? categoryId;
    final darwinActions = _darwinActions(request);
    if (_isIOS && darwinActions.isNotEmpty) {
      categoryId = '${NotificationIds.categoryPrefix}${ids.first}';
      await _registerDarwinCategory(
        DarwinNotificationCategory(categoryId, actions: darwinActions),
      );
    }

    return _PreparedNotification(
      ids: ids,
      payload: _encodePayload(request),
      imageBytes: imageBytes,
      attachmentPath: attachmentPath,
      categoryId: categoryId,
      warnings: warnings,
    );
  }

  Future<String> _writeAttachment(String url, Uint8List bytes, int id) async {
    final path = Uri.parse(url).path.toLowerCase();
    const known = ['.png', '.jpg', '.jpeg', '.gif', '.heic'];
    final extension = known.firstWhere(path.endsWith, orElse: () => '.jpg');
    final file = File('${Directory.systemTemp.path}/pns_image_$id$extension');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<void> _registerDarwinCategory(
    DarwinNotificationCategory category,
  ) async {
    _darwinCategories
      ..remove(category.identifier)
      ..[category.identifier] = category;
    while (_darwinCategories.length > AppConstants.maxDarwinCategories) {
      _darwinCategories.remove(_darwinCategories.keys.first);
    }
    // iOS registers categories during initialization, so re-initialize to
    // publish the updated set.
    await _initializePlugin();
  }

  /// Posts the notification, or each member and the summary of a group,
  /// through [post].
  Future<void> _post(
    NotificationRequest request,
    _PreparedNotification prepared,
    Future<void> Function(
      int id,
      String title,
      String body,
      NotificationDetails details,
    )
    post,
  ) async {
    final grouped = request.hasSubType(AdvancedSubType.grouped);
    if (!grouped) {
      await post(
        prepared.ids.first,
        request.title,
        _iosBody(request, request.body),
        _details(request, prepared, body: request.body),
      );
      return;
    }

    final config = request.advancedConfig!;
    final count = config.groupCount;
    for (var index = 0; index < count; index++) {
      final body = Strings.groupedBody(request.body, index + 1, count);
      await post(
        prepared.ids[index],
        request.title,
        _iosBody(request, body),
        _details(request, prepared, body: body, groupKey: config.groupKey),
      );
    }
    if (_isAndroid) {
      await post(
        prepared.ids[count],
        request.title,
        Strings.groupSummary(count),
        NotificationDetails(
          android: _androidDetails(
            request,
            groupKey: config.groupKey,
            setAsGroupSummary: true,
            style: InboxStyleInformation(
              const [],
              summaryText: Strings.groupSummary(count),
            ),
          ),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Progress
  // ---------------------------------------------------------------------------

  @override
  Future<void> updateProgress(
    NotificationRequest request,
    ProgressUpdate update,
  ) async {
    _ensureInitialized();
    final config = request.progressConfig;
    if (config == null) return;
    final id = _allocateIds(request).first;
    final running = update.phase == ProgressPhase.running;
    final indeterminate = config.mode == ProgressMode.indeterminate;
    final alert = update.isFirst || !running;
    final body = switch (update.phase) {
      ProgressPhase.running => request.body,
      ProgressPhase.completed => config.completionText,
      ProgressPhase.cancelled => Strings.progressCancelledBody,
    };
    final iosBody = !running
        ? body
        : indeterminate
        ? Strings.progressBodyIndeterminate(request.body)
        : Strings.progressBodyPercent(request.body, update.percent);

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId(request.priority, request.soundEnabled),
        Strings.channelName(request.priority.label, request.soundEnabled),
        importance: _importance(request.priority),
        priority: _androidPriority(request.priority),
        playSound: request.soundEnabled,
        onlyAlertOnce: running,
        showProgress: running,
        maxProgress: 100,
        progress: update.percent,
        indeterminate: running && indeterminate,
        ongoing: running,
        autoCancel: !running,
        subText: running && !indeterminate
            ? Strings.progressSubText(update.percent)
            : request.subtitle,
        actions: running
            ? const [
                AndroidNotificationAction(
                  NotificationIds.cancelProgressAction,
                  Strings.cancelAction,
                  cancelNotification: false,
                ),
              ]
            : null,
      ),
      iOS: DarwinNotificationDetails(
        subtitle: request.subtitle,
        presentAlert: alert,
        presentBanner: alert,
        presentList: true,
        presentSound: alert && request.soundEnabled,
        categoryIdentifier: running ? NotificationIds.progressCategory : null,
        interruptionLevel: alert
            ? _interruptionLevel(request.priority)
            : InterruptionLevel.passive,
      ),
    );

    await _plugin.show(
      id: id,
      title: request.title,
      body: _isIOS ? iosBody : body,
      notificationDetails: details,
      payload: _encodePayload(request),
    );
  }

  // ---------------------------------------------------------------------------
  // Cancellation
  // ---------------------------------------------------------------------------

  @override
  Future<void> cancel(String notificationId) async {
    final ids = _platformIds[notificationId];
    if (ids == null) return;
    for (final id in ids) {
      await _plugin.cancel(id: id);
    }
  }

  @override
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ---------------------------------------------------------------------------
  // Detail builders
  // ---------------------------------------------------------------------------

  NotificationDetails _details(
    NotificationRequest request,
    _PreparedNotification prepared, {
    required String body,
    String? groupKey,
  }) {
    return NotificationDetails(
      android: _androidDetails(
        request,
        style: _androidStyle(request, prepared, body),
        largeIcon:
            request.type == NotificationType.normal &&
                prepared.imageBytes != null
            ? ByteArrayAndroidBitmap(prepared.imageBytes!)
            : null,
        actions: _androidActions(request),
        groupKey: groupKey,
      ),
      iOS: DarwinNotificationDetails(
        subtitle: request.subtitle,
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: request.soundEnabled,
        threadIdentifier: groupKey,
        categoryIdentifier: prepared.categoryId,
        interruptionLevel: _interruptionLevel(request.priority),
        attachments: prepared.attachmentPath == null
            ? null
            : [DarwinNotificationAttachment(prepared.attachmentPath!)],
      ),
    );
  }

  AndroidNotificationDetails _androidDetails(
    NotificationRequest request, {
    StyleInformation? style,
    AndroidBitmap<Object>? largeIcon,
    List<AndroidNotificationAction>? actions,
    String? groupKey,
    bool setAsGroupSummary = false,
  }) {
    return AndroidNotificationDetails(
      _channelId(request.priority, request.soundEnabled),
      Strings.channelName(request.priority.label, request.soundEnabled),
      channelDescription: Strings.channelDescription(
        request.priority.label,
        request.soundEnabled,
      ),
      importance: _importance(request.priority),
      priority: _androidPriority(request.priority),
      playSound: request.soundEnabled,
      subText: request.subtitle,
      styleInformation: style,
      largeIcon: largeIcon,
      actions: actions,
      groupKey: groupKey,
      setAsGroupSummary: setAsGroupSummary,
    );
  }

  /// Picks the Android expanded style. Big picture wins over big text.
  StyleInformation? _androidStyle(
    NotificationRequest request,
    _PreparedNotification prepared,
    String body,
  ) {
    final config = request.advancedConfig;
    if (config == null) return null;
    if (config.has(AdvancedSubType.bigPicture) && prepared.imageBytes != null) {
      return BigPictureStyleInformation(
        ByteArrayAndroidBitmap(prepared.imageBytes!),
        contentTitle: request.title,
        summaryText: body,
      );
    }
    final expanded = _expandedText(request, body);
    if (expanded != body) {
      return BigTextStyleInformation(expanded, contentTitle: request.title);
    }
    return null;
  }

  /// The long text shown when expanded: the expanded text (or [body]) plus
  /// the custom payload, if any.
  String _expandedText(NotificationRequest request, String body) {
    final config = request.advancedConfig;
    if (config == null) return body;
    var text = config.has(AdvancedSubType.expandableText)
        ? (config.expandedText ?? body)
        : body;
    final payload = config.customPayload;
    if (config.has(AdvancedSubType.customPayload) && payload != null) {
      text =
          '$text\n\n${Strings.customPayloadBody(JsonUtils.compact(payload))}';
    }
    return text;
  }

  /// iOS has no expanded style: the long text becomes the body.
  String _iosBody(NotificationRequest request, String body) =>
      _expandedText(request, body);

  List<AndroidNotificationAction>? _androidActions(
    NotificationRequest request,
  ) {
    final actions = <AndroidNotificationAction>[
      for (final option in request.options)
        AndroidNotificationAction(
          option.actionId,
          option.label,
          showsUserInterface: option.actionType == OptionActionType.openApp,
          cancelNotification: option.actionType != OptionActionType.custom,
        ),
      if (request.hasSubType(AdvancedSubType.inlineReply))
        const AndroidNotificationAction(
          NotificationIds.inlineReplyAction,
          Strings.replyAction,
          inputs: [
            AndroidNotificationActionInput(label: Strings.replyPlaceholder),
          ],
        ),
    ];
    return actions.isEmpty ? null : actions;
  }

  List<DarwinNotificationAction> _darwinActions(NotificationRequest request) {
    return [
      for (final option in request.options)
        DarwinNotificationAction.plain(
          option.actionId,
          option.label,
          options: switch (option.actionType) {
            OptionActionType.openApp => {
              DarwinNotificationActionOption.foreground,
            },
            OptionActionType.dismiss => {
              DarwinNotificationActionOption.destructive,
            },
            OptionActionType.custom => const {},
          },
        ),
      if (request.hasSubType(AdvancedSubType.inlineReply))
        DarwinNotificationAction.text(
          NotificationIds.inlineReplyAction,
          Strings.replyAction,
          buttonTitle: Strings.replySend,
          placeholder: Strings.replyPlaceholder,
        ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _ensureInitialized() {
    if (!_initialized) {
      throw const NotificationException(Strings.errorServiceNotInitialized);
    }
  }

  /// Returns the platform IDs of [request], allocating them on first use.
  ///
  /// Grouped notifications get one ID per member plus one for the summary.
  List<int> _allocateIds(NotificationRequest request) {
    return _platformIds.putIfAbsent(request.id, () {
      final count = request.hasSubType(AdvancedSubType.grouped)
          ? request.advancedConfig!.groupCount + 1
          : 1;
      final ids = List<int>.generate(count, (i) => _nextPlatformId + i);
      _nextPlatformId += count;
      return ids;
    });
  }

  String _encodePayload(NotificationRequest request) {
    return jsonEncode(<String, Object?>{
      NotificationIds.payloadIdKey: request.id,
      NotificationIds.payloadTypeKey: request.type.id,
      if (request.additionalInfo.isNotEmpty)
        NotificationIds.payloadAdditionalInfoKey: request.additionalInfo,
      if (request.advancedConfig?.customPayload != null &&
          request.hasSubType(AdvancedSubType.customPayload))
        NotificationIds.payloadCustomKey: request.advancedConfig!.customPayload,
    });
  }

  static String _channelId(NotificationPriority priority, bool sound) =>
      'pns_${priority.id}_${sound ? 'sound' : 'silent'}';

  static Importance _importance(NotificationPriority priority) =>
      switch (priority) {
        NotificationPriority.low => Importance.low,
        NotificationPriority.normal => Importance.defaultImportance,
        NotificationPriority.high => Importance.high,
        NotificationPriority.max => Importance.max,
      };

  static Priority _androidPriority(NotificationPriority priority) =>
      switch (priority) {
        NotificationPriority.low => Priority.low,
        NotificationPriority.normal => Priority.defaultPriority,
        NotificationPriority.high => Priority.high,
        NotificationPriority.max => Priority.max,
      };

  static InterruptionLevel _interruptionLevel(NotificationPriority priority) =>
      switch (priority) {
        NotificationPriority.low => InterruptionLevel.passive,
        NotificationPriority.normal => InterruptionLevel.active,
        NotificationPriority.high => InterruptionLevel.active,
        NotificationPriority.max => InterruptionLevel.timeSensitive,
      };
}

/// Everything resolved before a notification is posted.
class _PreparedNotification {
  const _PreparedNotification({
    required this.ids,
    required this.payload,
    required this.imageBytes,
    required this.attachmentPath,
    required this.categoryId,
    required this.warnings,
  });

  final List<int> ids;
  final String payload;
  final Uint8List? imageBytes;
  final String? attachmentPath;
  final String? categoryId;
  final List<String> warnings;
}
