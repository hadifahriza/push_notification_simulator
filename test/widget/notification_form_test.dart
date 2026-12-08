import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_notification_simulator/app/app.dart';
import 'package:push_notification_simulator/core/strings.dart';
import 'package:push_notification_simulator/features/notification_form/domain/models/notification_enums.dart';
import 'package:push_notification_simulator/services/providers.dart';

import '../helpers/fake_notification_service.dart';

void main() {
  late FakeNotificationService service;

  Future<void> pumpApp(WidgetTester tester) async {
    service = FakeNotificationService();
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [notificationServiceProvider.overrideWithValue(service)],
        child: const PushNotificationSimulatorApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(EditableText),
  );

  Future<void> selectType(WidgetTester tester, NotificationType type) async {
    await tester.tap(find.byKey(const ValueKey('field_type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(type.label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('shows errors and sends nothing when required fields are empty', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('button_send_now')));
    await tester.pumpAndSettle();

    expect(find.text(Strings.errorRequired), findsNWidgets(2));
    expect(find.text(Strings.formHasErrors), findsOneWidget);
    expect(service.shown, isEmpty);
  });

  testWidgets('rejects a whitespace-only title', (tester) async {
    await pumpApp(tester);

    await tester.enterText(field('field_title'), '   ');
    await tester.enterText(field('field_body'), 'Body');
    await tester.tap(find.byKey(const ValueKey('button_send_now')));
    await tester.pumpAndSettle();

    expect(find.text(Strings.errorBlank), findsOneWidget);
    expect(service.shown, isEmpty);
  });

  testWidgets('sends a valid normal notification and records it in history', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.enterText(field('field_title'), 'Order shipped');
    await tester.enterText(field('field_body'), 'On its way');
    await tester.tap(find.byKey(const ValueKey('button_send_now')));
    await tester.pumpAndSettle();

    expect(service.shown, hasLength(1));
    expect(service.shown.single.title, 'Order shipped');
    expect(service.shown.single.type, NotificationType.normal);
    expect(find.text(Strings.notificationSent), findsOneWidget);

    // The snack bar's action also says "History": tap the navigation icon.
    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Order shipped'), findsOneWidget);
    expect(find.text(Strings.statusSent), findsOneWidget);
  });

  testWidgets('shows the Schedule button only when a delay is set', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byKey(const ValueKey('button_schedule')), findsNothing);

    await tester.enterText(field('field_delay'), '10');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('button_schedule')), findsOneWidget);

    await tester.enterText(field('field_title'), 'Later');
    await tester.enterText(field('field_body'), 'Body');
    await tester.tap(find.byKey(const ValueKey('button_schedule')));
    await tester.pumpAndSettle();

    expect(service.scheduled.single.scheduledAt, isNotNull);
    expect(service.shown, isEmpty);
  });

  testWidgets('with_options shows button fields and validates action IDs', (
    tester,
  ) async {
    await pumpApp(tester);
    await selectType(tester, NotificationType.withOptions);

    expect(find.text(Strings.sectionOptions), findsOneWidget);
    expect(find.text(Strings.optionNumber(1)), findsOneWidget);

    await tester.enterText(field('field_title'), 'Request');
    await tester.enterText(field('field_body'), 'Body');
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(TextFormField, Strings.fieldOptionLabel),
        matching: find.byType(EditableText),
      ),
      'Accept',
    );
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(TextFormField, Strings.fieldOptionActionId),
        matching: find.byType(EditableText),
      ),
      'Bad-ID',
    );
    await tester.tap(find.byKey(const ValueKey('button_send_now')));
    await tester.pumpAndSettle();
    expect(find.text(Strings.errorActionIdFormat), findsOneWidget);
    expect(service.shown, isEmpty);

    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(TextFormField, Strings.fieldOptionActionId),
        matching: find.byType(EditableText),
      ),
      'accept',
    );
    await tester.tap(find.byKey(const ValueKey('button_send_now')));
    await tester.pumpAndSettle();
    expect(service.shown.single.options.single.actionId, 'accept');
  });

  testWidgets('advanced shows fields for the selected sub-types', (
    tester,
  ) async {
    await pumpApp(tester);
    await selectType(tester, NotificationType.advanced);

    expect(find.byKey(const ValueKey('field_big_picture_url')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('subtype_big_picture')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('field_big_picture_url')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('subtype_grouped')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('field_group_key')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('subtype_scheduled')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('button_send_now')), findsNothing);
    expect(find.byKey(const ValueKey('button_schedule')), findsOneWidget);
  });

  testWidgets('the preview updates with the form', (tester) async {
    await pumpApp(tester);
    await tester.enterText(field('field_title'), 'Live title');
    await tester.pump();

    await tester.tap(find.text(Strings.navPreview));
    await tester.pumpAndSettle();
    expect(find.text('Live title'), findsNWidgets(2));
  });
}
