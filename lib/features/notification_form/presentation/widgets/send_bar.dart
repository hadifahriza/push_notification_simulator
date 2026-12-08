import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/app_shell.dart';
import '../../../../core/strings.dart';
import '../../domain/models/notification_enums.dart';
import '../notification_form_controller.dart';

/// The bottom bar with the Send now and Schedule buttons.
///
/// Send now is hidden when the scheduled sub-type is selected. Schedule is
/// shown when there is a delay above 0 or the scheduled sub-type is
/// selected.
class SendBar extends ConsumerWidget {
  /// Creates the bar.
  const SendBar({super.key});

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref, {
    required bool schedule,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(notificationFormControllerProvider.notifier)
        .submit(schedule: schedule);
    final message = switch (result.status) {
      SubmitStatus.invalid => Strings.formHasErrors,
      SubmitStatus.sent => Strings.notificationSent,
      SubmitStatus.progressStarted => Strings.progressStarted,
      SubmitStatus.scheduled => Strings.notificationScheduled(
        DateFormat.Hms().format(result.scheduledAt ?? DateTime.now()),
      ),
      SubmitStatus.failed => Strings.sendFailed(result.message ?? ''),
    };
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 4),
          // A SnackBar with an action persists by default; let it auto-close.
          persist: false,
          action: result.status == SubmitStatus.invalid
              ? null
              : SnackBarAction(
                  label: Strings.viewHistory,
                  onPressed: () => ref
                      .read(selectedTabProvider.notifier)
                      .select(AppTab.history),
                ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationFormControllerProvider);
    final draft = state.draft;
    final scheduledOnly = draft.hasSubType(AdvancedSubType.scheduled);
    final busy = state.isSubmitting;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainer,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
        ),
        child: Row(
          children: [
            if (busy)
              const Padding(
                padding: EdgeInsets.only(right: 12),
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            const Spacer(),
            if (draft.canSchedule)
              Padding(
                padding: EdgeInsets.only(left: scheduledOnly ? 0 : 8),
                child: FilledButton.tonalIcon(
                  key: const ValueKey('button_schedule'),
                  onPressed: busy
                      ? null
                      : () => _submit(context, ref, schedule: true),
                  icon: const Icon(Icons.schedule),
                  label: const Text(Strings.schedule),
                ),
              ),
            if (!scheduledOnly)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: FilledButton.icon(
                  key: const ValueKey('button_send_now'),
                  onPressed: busy
                      ? null
                      : () => _submit(context, ref, schedule: false),
                  icon: const Icon(Icons.send),
                  label: const Text(Strings.sendNow),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
