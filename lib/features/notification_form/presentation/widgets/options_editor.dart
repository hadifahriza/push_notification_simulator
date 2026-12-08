import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants.dart';
import '../../../../core/strings.dart';
import '../../domain/draft_validator.dart';
import '../../domain/models/notification_enums.dart';
import '../notification_form_controller.dart';
import 'form_fields.dart';

/// Edits the action buttons of a `with_options` notification.
class OptionsEditor extends ConsumerWidget {
  /// Creates the editor.
  const OptionsEditor({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationFormControllerProvider);
    final controller = ref.read(notificationFormControllerProvider.notifier);
    final options = state.draft.options;
    final listError = state.errorFor(FormFieldKeys.options);

    return FormSection(
      title: Strings.sectionOptions,
      children: [
        for (var i = 0; i < options.length; i++)
          Card(
            key: ValueKey('option_${options[i].uid}'),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          Strings.optionNumber(i + 1),
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: Strings.removeOption,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            controller.removeOption(options[i].uid),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          key: ValueKey('option_label_${options[i].uid}'),
                          label: Strings.fieldOptionLabel,
                          initialValue: options[i].label,
                          maxLength: AppConstants.optionLabelMaxLength,
                          errorText: state.errorFor(
                            FormFieldKeys.optionLabel(options[i].uid),
                          ),
                          onChanged: (value) => controller.updateOption(
                            options[i].uid,
                            (option) => option.copyWith(label: value),
                          ),
                        ),
                        const SizedBox(height: 4),
                        AppTextField(
                          key: ValueKey('option_id_${options[i].uid}'),
                          label: Strings.fieldOptionActionId,
                          initialValue: options[i].actionId,
                          maxLength: AppConstants.actionIdMaxLength,
                          helperText: Strings.fieldOptionActionIdHelper,
                          errorText: state.errorFor(
                            FormFieldKeys.optionActionId(options[i].uid),
                          ),
                          onChanged: (value) => controller.updateOption(
                            options[i].uid,
                            (option) => option.copyWith(actionId: value),
                          ),
                        ),
                        const SizedBox(height: 12),
                        LabeledDropdown<OptionActionType>(
                          label: Strings.fieldOptionActionType,
                          value: options[i].actionType,
                          items: OptionActionType.values,
                          labelOf: (type) => type.label,
                          onChanged: (type) => controller.updateOption(
                            options[i].uid,
                            (option) => option.copyWith(actionType: type),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (listError != null) InlineError(listError),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: options.length >= AppConstants.maxOptions
                ? null
                : controller.addOption,
            icon: const Icon(Icons.add),
            label: const Text(Strings.addOption),
          ),
        ),
      ],
    );
  }
}
