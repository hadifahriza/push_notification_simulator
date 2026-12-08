import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/strings.dart';
import '../../domain/draft_validator.dart';
import '../../domain/notification_draft.dart';
import '../notification_form_controller.dart';
import 'form_fields.dart';
import 'json_editor.dart';

/// Edits the additional info as key/value pairs or as raw JSON.
class AdditionalInfoEditor extends ConsumerWidget {
  /// Creates the editor.
  const AdditionalInfoEditor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationFormControllerProvider);
    final controller = ref.read(notificationFormControllerProvider.notifier);
    final draft = state.draft;

    return FormSection(
      title: Strings.sectionAdditionalInfo,
      children: [
        SegmentedButton<AdditionalInfoMode>(
          segments: const [
            ButtonSegment(
              value: AdditionalInfoMode.keyValue,
              icon: Icon(Icons.list),
              label: Text(Strings.additionalInfoKeyValue),
            ),
            ButtonSegment(
              value: AdditionalInfoMode.json,
              icon: Icon(Icons.data_object),
              label: Text(Strings.additionalInfoJson),
            ),
          ],
          selected: {draft.additionalInfoMode},
          onSelectionChanged: (selection) {
            final switched = controller.setAdditionalInfoMode(selection.first);
            if (!switched) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(Strings.cannotSwitchInvalidJson)),
              );
            }
          },
        ),
        if (draft.additionalInfoMode == AdditionalInfoMode.json)
          JsonEditor(
            key: const ValueKey('field_additional_json'),
            label: Strings.fieldJson,
            value: draft.additionalInfoJson,
            errorText: state.errorFor(FormFieldKeys.additionalInfoJson),
            onChanged: (value) => controller.updateDraft(
              (d) => d.copyWith(additionalInfoJson: value),
            ),
            onFormat: controller.formatAdditionalInfoJson,
          )
        else ...[
          for (final pair in draft.additionalInfoPairs)
            Row(
              key: ValueKey('pair_${pair.uid}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: Strings.fieldKey,
                    initialValue: pair.key,
                    errorText: state.errorFor(FormFieldKeys.pairKey(pair.uid)),
                    onChanged: (value) => controller.updatePair(
                      pair.uid,
                      (p) => p.copyWith(key: value),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppTextField(
                    label: Strings.fieldValue,
                    initialValue: pair.value,
                    onChanged: (value) => controller.updatePair(
                      pair.uid,
                      (p) => p.copyWith(value: value),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: Strings.removePair,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () => controller.removePair(pair.uid),
                ),
              ],
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: controller.addPair,
              icon: const Icon(Icons.add),
              label: const Text(Strings.addPair),
            ),
          ),
        ],
      ],
    );
  }
}
