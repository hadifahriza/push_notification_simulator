import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants.dart';
import '../../../../core/strings.dart';
import '../../domain/draft_validator.dart';
import '../../domain/models/notification_enums.dart';
import '../notification_form_controller.dart';
import 'form_fields.dart';

/// Edits the settings of a `with_progress` notification.
class ProgressFields extends ConsumerWidget {
  /// Creates the fields.
  const ProgressFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationFormControllerProvider);
    final controller = ref.read(notificationFormControllerProvider.notifier);
    final draft = state.draft;

    return FormSection(
      title: Strings.sectionProgress,
      children: [
        AppTextField(
          key: const ValueKey('field_duration'),
          label: Strings.fieldDuration,
          initialValue: draft.durationSeconds,
          numeric: true,
          helperText: Strings.errorRange(
            AppConstants.progressMinSeconds,
            AppConstants.progressMaxSeconds,
          ),
          errorText: state.errorFor(FormFieldKeys.duration),
          onChanged: (value) =>
              controller.updateDraft((d) => d.copyWith(durationSeconds: value)),
        ),
        Text(
          Strings.fieldProgressMode,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        SegmentedButton<ProgressMode>(
          segments: [
            for (final mode in ProgressMode.values)
              ButtonSegment(value: mode, label: Text(mode.label)),
          ],
          selected: {draft.progressMode},
          onSelectionChanged: (selection) => controller.updateDraft(
            (d) => d.copyWith(progressMode: selection.first),
          ),
        ),
        AppTextField(
          key: const ValueKey('field_interval'),
          label: Strings.fieldUpdateInterval,
          initialValue: draft.updateIntervalMs,
          numeric: true,
          helperText: Strings.errorRange(
            AppConstants.progressMinIntervalMs,
            AppConstants.progressMaxIntervalMs,
          ),
          errorText: state.errorFor(FormFieldKeys.updateInterval),
          onChanged: (value) => controller.updateDraft(
            (d) => d.copyWith(updateIntervalMs: value),
          ),
        ),
        AppTextField(
          key: const ValueKey('field_completion'),
          label: Strings.fieldCompletionText,
          initialValue: draft.completionText,
          hintText: Strings.defaultCompletionText,
          maxLength: AppConstants.completionTextMaxLength,
          errorText: state.errorFor(FormFieldKeys.completionText),
          onChanged: (value) =>
              controller.updateDraft((d) => d.copyWith(completionText: value)),
        ),
      ],
    );
  }
}
