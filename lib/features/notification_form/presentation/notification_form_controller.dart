import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../core/errors.dart';
import '../../../core/json_utils.dart';
import '../../../core/strings.dart';
import '../../../services/notification_simulator.dart';
import '../../../services/providers.dart';
import '../data/sample_drafts.dart';
import '../domain/draft_validator.dart';
import '../domain/models/notification_enums.dart';
import '../domain/notification_draft.dart';
import '../domain/notification_request_factory.dart';

/// Provides the [DraftValidator]. Override in tests to control time.
final draftValidatorProvider = Provider<DraftValidator>(
  (ref) => const DraftValidator(),
);

/// Provides the [NotificationRequestFactory]. Override in tests to control
/// IDs and time.
final notificationRequestFactoryProvider = Provider<NotificationRequestFactory>(
  (ref) => NotificationRequestFactory(),
);

/// Provides the compose form state and its [NotificationFormController].
final notificationFormControllerProvider =
    NotifierProvider<NotificationFormController, NotificationFormState>(
      NotificationFormController.new,
    );

/// The state of the compose form.
@immutable
class NotificationFormState {
  /// Creates a form state.
  const NotificationFormState({
    required this.draft,
    this.errors = const <String, String>{},
    this.showErrors = false,
    this.isSubmitting = false,
    this.generation = 0,
  });

  /// The current raw input.
  final NotificationDraft draft;

  /// Live validation errors of [draft], keyed by `FormFieldKeys`.
  final Map<String, String> errors;

  /// Whether errors are shown under fields. Becomes `true` after the first
  /// submit attempt.
  final bool showErrors;

  /// Whether a submission is in progress.
  final bool isSubmitting;

  /// Changes when the draft is replaced (reset or example), so text fields
  /// can rebuild with new initial values.
  final int generation;

  /// Whether [draft] is valid.
  bool get isValid => errors.isEmpty;

  /// Returns the error for [key] when errors are visible, otherwise `null`.
  String? errorFor(String key) => showErrors ? errors[key] : null;

  /// Returns a copy with the given fields replaced.
  NotificationFormState copyWith({
    NotificationDraft? draft,
    Map<String, String>? errors,
    bool? showErrors,
    bool? isSubmitting,
    int? generation,
  }) {
    return NotificationFormState(
      draft: draft ?? this.draft,
      errors: errors ?? this.errors,
      showErrors: showErrors ?? this.showErrors,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      generation: generation ?? this.generation,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationFormState &&
      other.draft == draft &&
      mapEquals(other.errors, errors) &&
      other.showErrors == showErrors &&
      other.isSubmitting == isSubmitting &&
      other.generation == generation;

  @override
  int get hashCode => Object.hash(
    draft,
    Object.hashAll(errors.entries.map((e) => Object.hash(e.key, e.value))),
    showErrors,
    isSubmitting,
    generation,
  );
}

/// The kind of [SubmitResult].
enum SubmitStatus {
  /// The draft has errors. Nothing was sent.
  invalid,

  /// The notification was shown.
  sent,

  /// The notification was scheduled.
  scheduled,

  /// A progress notification started.
  progressStarted,

  /// Sending failed.
  failed,
}

/// The result of [NotificationFormController.submit].
@immutable
class SubmitResult {
  /// Creates a result with a [status], an optional [scheduledAt] time and
  /// an optional error [message].
  const SubmitResult(this.status, {this.scheduledAt, this.message});

  /// What happened.
  final SubmitStatus status;

  /// The delivery time, for [SubmitStatus.scheduled].
  final DateTime? scheduledAt;

  /// The error message, for [SubmitStatus.failed].
  final String? message;
}

/// Holds the compose form and submits it.
///
/// Widgets call the update methods on every change. The controller keeps
/// the draft immutable, re-validates it and, on submit, builds a request and
/// hands it to the notification simulator.
class NotificationFormController extends Notifier<NotificationFormState> {
  int _nextUid = 1;

  int _uid() => _nextUid++;

  @override
  NotificationFormState build() => _stateFor(const NotificationDraft());

  NotificationFormState _stateFor(
    NotificationDraft draft, {
    bool showErrors = false,
    int generation = 0,
  }) {
    return NotificationFormState(
      draft: draft,
      errors: ref.read(draftValidatorProvider).validate(draft),
      showErrors: showErrors,
      generation: generation,
    );
  }

  /// Applies [change] to the draft and re-validates it.
  void updateDraft(NotificationDraft Function(NotificationDraft draft) change) {
    final draft = change(state.draft);
    if (draft == state.draft) return;
    state = state.copyWith(
      draft: draft,
      errors: ref.read(draftValidatorProvider).validate(draft),
    );
  }

  /// Selects [type]. Adds a first button when switching to
  /// [NotificationType.withOptions] with no buttons.
  void setType(NotificationType type) {
    updateDraft((draft) {
      final needsOption =
          type == NotificationType.withOptions && draft.options.isEmpty;
      return draft.copyWith(
        type: type,
        options: needsOption ? [OptionDraft(uid: _uid())] : null,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Options
  // ---------------------------------------------------------------------------

  /// Adds an empty action button, up to the maximum.
  void addOption() {
    if (state.draft.options.length >= AppConstants.maxOptions) return;
    updateDraft(
      (draft) => draft.copyWith(
        options: [
          ...draft.options,
          OptionDraft(uid: _uid()),
        ],
      ),
    );
  }

  /// Removes the action button with [uid].
  void removeOption(int uid) {
    updateDraft(
      (draft) => draft.copyWith(
        options: [
          for (final option in draft.options)
            if (option.uid != uid) option,
        ],
      ),
    );
  }

  /// Applies [change] to the action button with [uid].
  void updateOption(int uid, OptionDraft Function(OptionDraft option) change) {
    updateDraft(
      (draft) => draft.copyWith(
        options: [
          for (final option in draft.options)
            option.uid == uid ? change(option) : option,
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Additional info
  // ---------------------------------------------------------------------------

  /// Adds an empty key/value pair.
  void addPair() {
    updateDraft(
      (draft) => draft.copyWith(
        additionalInfoPairs: [
          ...draft.additionalInfoPairs,
          KeyValueDraft(uid: _uid()),
        ],
      ),
    );
  }

  /// Removes the pair with [uid].
  void removePair(int uid) {
    updateDraft(
      (draft) => draft.copyWith(
        additionalInfoPairs: [
          for (final pair in draft.additionalInfoPairs)
            if (pair.uid != uid) pair,
        ],
      ),
    );
  }

  /// Applies [change] to the pair with [uid].
  void updatePair(int uid, KeyValueDraft Function(KeyValueDraft pair) change) {
    updateDraft(
      (draft) => draft.copyWith(
        additionalInfoPairs: [
          for (final pair in draft.additionalInfoPairs)
            pair.uid == uid ? change(pair) : pair,
        ],
      ),
    );
  }

  /// Switches the additional info editor to [mode], converting the content.
  ///
  /// Returns `false` (and keeps JSON mode) when switching to key/value mode
  /// while the JSON is invalid.
  bool setAdditionalInfoMode(AdditionalInfoMode mode) {
    final draft = state.draft;
    if (mode == draft.additionalInfoMode) return true;
    switch (mode) {
      case AdditionalInfoMode.json:
        final map = NotificationRequestFactory.resolveAdditionalInfo(draft);
        updateDraft(
          (d) => d.copyWith(
            additionalInfoMode: mode,
            additionalInfoJson: map.isEmpty ? '' : JsonUtils.pretty(map),
          ),
        );
      case AdditionalInfoMode.keyValue:
        final source = draft.additionalInfoJson;
        final map = source.trim().isEmpty
            ? const <String, dynamic>{}
            : JsonUtils.tryParseObject(source);
        if (map == null) return false;
        updateDraft(
          (d) => d.copyWith(
            additionalInfoMode: mode,
            additionalInfoPairs: [
              for (final entry in map.entries)
                KeyValueDraft(
                  uid: _uid(),
                  key: entry.key,
                  value: entry.value is String
                      ? entry.value as String
                      : JsonUtils.compact(entry.value),
                ),
            ],
          ),
        );
    }
    _bumpGeneration();
    return true;
  }

  /// Pretty-prints the additional info JSON when it is valid.
  void formatAdditionalInfoJson() {
    final map = JsonUtils.tryParseObject(state.draft.additionalInfoJson);
    if (map == null) return;
    updateDraft((d) => d.copyWith(additionalInfoJson: JsonUtils.pretty(map)));
    _bumpGeneration();
  }

  /// Pretty-prints the custom payload JSON when it is valid.
  void formatCustomPayloadJson() {
    final map = JsonUtils.tryParseObject(state.draft.customPayloadJson);
    if (map == null) return;
    updateDraft((d) => d.copyWith(customPayloadJson: JsonUtils.pretty(map)));
    _bumpGeneration();
  }

  // ---------------------------------------------------------------------------
  // Advanced
  // ---------------------------------------------------------------------------

  /// Selects or deselects [subType].
  void toggleSubType(AdvancedSubType subType, bool selected) {
    updateDraft((draft) {
      final subTypes = {...draft.subTypes};
      selected ? subTypes.add(subType) : subTypes.remove(subType);
      return draft.copyWith(subTypes: subTypes);
    });
  }

  /// Sets or clears (with `null`) the scheduled date.
  void setScheduledAt(DateTime? value) {
    updateDraft((draft) => draft.copyWith(scheduledAt: value));
  }

  // ---------------------------------------------------------------------------
  // Whole form
  // ---------------------------------------------------------------------------

  /// Clears the form.
  void reset() {
    state = _stateFor(
      const NotificationDraft(),
      generation: state.generation + 1,
    );
  }

  /// Replaces the form with the example for the current type.
  void loadExample() {
    final draft = SampleDrafts.forType(state.draft.type, nextUid: _uid);
    state = _stateFor(draft, generation: state.generation + 1);
  }

  void _bumpGeneration() {
    state = state.copyWith(generation: state.generation + 1);
  }

  /// Validates the draft and sends it.
  ///
  /// When [schedule] is `true`, the notification is delivered at the
  /// scheduled time or after the delay; otherwise immediately. Returns the
  /// result for the UI to report. Errors become visible after the first
  /// call.
  Future<SubmitResult> submit({required bool schedule}) async {
    if (state.isSubmitting) return const SubmitResult(SubmitStatus.invalid);
    final errors = ref.read(draftValidatorProvider).validate(state.draft);
    state = state.copyWith(errors: errors, showErrors: true);
    if (errors.isNotEmpty) return const SubmitResult(SubmitStatus.invalid);

    final request = ref
        .read(notificationRequestFactoryProvider)
        .create(state.draft, schedule: schedule);
    state = state.copyWith(isSubmitting: true);
    try {
      final outcome = await ref
          .read(notificationSimulatorProvider)
          .send(request);
      return switch (outcome) {
        SendOutcome.sent => const SubmitResult(SubmitStatus.sent),
        SendOutcome.scheduled => SubmitResult(
          SubmitStatus.scheduled,
          scheduledAt: request.scheduledAt,
        ),
        SendOutcome.progressStarted => const SubmitResult(
          SubmitStatus.progressStarted,
        ),
      };
    } on NotificationException catch (error) {
      return SubmitResult(SubmitStatus.failed, message: error.message);
    } on Object catch (error) {
      return SubmitResult(
        SubmitStatus.failed,
        message: '${Strings.errorUnexpected}: $error',
      );
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }
}
