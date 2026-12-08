import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants.dart';
import '../../../../core/strings.dart';
import '../../domain/draft_validator.dart';
import '../../domain/models/notification_enums.dart';
import '../notification_form_controller.dart';
import 'form_fields.dart';
import 'json_editor.dart';

/// Edits the sub-types of an `advanced` notification and the fields each
/// selected sub-type needs.
class AdvancedFields extends ConsumerWidget {
  /// Creates the fields.
  const AdvancedFields({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationFormControllerProvider);
    final controller = ref.read(notificationFormControllerProvider.notifier);
    final draft = state.draft;
    bool has(AdvancedSubType subType) => draft.subTypes.contains(subType);
    final subTypesError = state.errorFor(FormFieldKeys.subTypes);

    return FormSection(
      title: Strings.sectionAdvanced,
      children: [
        Text(
          Strings.fieldSubTypes,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final subType in AdvancedSubType.values)
              FilterChip(
                key: ValueKey('subtype_${subType.id}'),
                label: Text(subType.label),
                selected: has(subType),
                onSelected: (selected) =>
                    controller.toggleSubType(subType, selected),
              ),
          ],
        ),
        if (subTypesError != null) InlineError(subTypesError),
        if (has(AdvancedSubType.bigPicture))
          AppTextField(
            key: const ValueKey('field_big_picture_url'),
            label: Strings.fieldImageUrl,
            initialValue: draft.imageUrl,
            keyboardType: TextInputType.url,
            errorText: state.errorFor(FormFieldKeys.imageUrl),
            onChanged: (value) =>
                controller.updateDraft((d) => d.copyWith(imageUrl: value)),
          ),
        if (has(AdvancedSubType.bigPicture) &&
            has(AdvancedSubType.expandableText))
          Text(
            Strings.bigPictureOverridesBigText,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (has(AdvancedSubType.expandableText))
          AppTextField(
            key: const ValueKey('field_expanded_text'),
            label: Strings.fieldExpandedText,
            initialValue: draft.expandedText,
            helperText: Strings.fieldExpandedTextHelper,
            maxLength: AppConstants.expandedTextMaxLength,
            minLines: 3,
            maxLines: 8,
            errorText: state.errorFor(FormFieldKeys.expandedText),
            onChanged: (value) =>
                controller.updateDraft((d) => d.copyWith(expandedText: value)),
          ),
        if (has(AdvancedSubType.scheduled))
          _ScheduledAtField(
            value: draft.scheduledAt,
            errorText: state.errorFor(FormFieldKeys.scheduledAt),
            onChanged: controller.setScheduledAt,
          ),
        if (has(AdvancedSubType.grouped))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: AppTextField(
                  key: const ValueKey('field_group_key'),
                  label: Strings.fieldGroupKey,
                  initialValue: draft.groupKey,
                  maxLength: AppConstants.groupKeyMaxLength,
                  errorText: state.errorFor(FormFieldKeys.groupKey),
                  onChanged: (value) => controller.updateDraft(
                    (d) => d.copyWith(groupKey: value),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: AppTextField(
                  key: const ValueKey('field_group_count'),
                  label: Strings.fieldGroupCount,
                  initialValue: draft.groupCount,
                  numeric: true,
                  helperText:
                      '${AppConstants.groupMinCount}–${AppConstants.groupMaxCount}',
                  errorText: state.errorFor(FormFieldKeys.groupCount),
                  onChanged: (value) => controller.updateDraft(
                    (d) => d.copyWith(groupCount: value),
                  ),
                ),
              ),
            ],
          ),
        if (has(AdvancedSubType.customPayload))
          JsonEditor(
            key: const ValueKey('field_custom_payload'),
            label: Strings.fieldCustomPayload,
            value: draft.customPayloadJson,
            errorText: state.errorFor(FormFieldKeys.customPayload),
            onChanged: (value) => controller.updateDraft(
              (d) => d.copyWith(customPayloadJson: value),
            ),
            onFormat: controller.formatCustomPayloadJson,
          ),
      ],
    );
  }
}

/// Shows the picked schedule date with buttons to pick or clear it.
class _ScheduledAtField extends StatelessWidget {
  const _ScheduledAtField({
    required this.value,
    required this.errorText,
    required this.onChanged,
  });

  final DateTime? value;
  final String? errorText;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final initial = value ?? now.add(const Duration(minutes: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;
    onChanged(
      DateTime(date.year, date.month, date.day, time.hour, time.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = value == null
        ? Strings.fieldScheduledAtEmpty
        : DateFormat.yMMMd().add_Hm().format(value!);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: Strings.fieldScheduledAt,
        errorText: errorText,
        errorMaxLines: 2,
        contentPadding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      ),
      child: Row(
        children: [
          Expanded(child: Text(text)),
          if (value != null)
            IconButton(
              tooltip: Strings.clearDateTime,
              icon: const Icon(Icons.clear),
              onPressed: () => onChanged(null),
            ),
          TextButton.icon(
            key: const ValueKey('pick_scheduled_at'),
            onPressed: () => _pick(context),
            icon: const Icon(Icons.event),
            label: const Text(Strings.pickDateTime),
          ),
        ],
      ),
    );
  }
}
