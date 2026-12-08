import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../domain/draft_validator.dart';
import '../domain/models/notification_enums.dart';
import 'notification_form_controller.dart';
import 'widgets/additional_info_editor.dart';
import 'widgets/advanced_fields.dart';
import 'widgets/form_fields.dart';
import 'widgets/options_editor.dart';
import 'widgets/permission_banner.dart';
import 'widgets/progress_fields.dart';
import 'widgets/send_bar.dart';

/// Menu entries of the form screen.
enum _FormMenu { example, reset }

/// The compose screen: type selector, dynamic fields and send buttons.
class NotificationFormScreen extends ConsumerWidget {
  /// Creates the screen.
  const NotificationFormScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationFormControllerProvider);
    final controller = ref.read(notificationFormControllerProvider.notifier);
    final draft = state.draft;

    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.formTitle),
        actions: [
          PopupMenuButton<_FormMenu>(
            onSelected: (item) => switch (item) {
              _FormMenu.example => controller.loadExample(),
              _FormMenu.reset => controller.reset(),
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _FormMenu.example,
                child: ListTile(
                  leading: Icon(Icons.auto_awesome_outlined),
                  title: Text(Strings.loadExample),
                ),
              ),
              PopupMenuItem(
                value: _FormMenu.reset,
                child: ListTile(
                  leading: Icon(Icons.restart_alt),
                  title: Text(Strings.resetForm),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: const SendBar(),
      body: ListView(
        // A new key rebuilds all fields when the draft is replaced.
        key: ValueKey('form_${state.generation}'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const PermissionBanner(),
          FormSection(
            title: Strings.sectionGeneral,
            children: [
              LabeledDropdown<NotificationType>(
                key: const ValueKey('field_type'),
                label: Strings.fieldType,
                value: draft.type,
                items: NotificationType.values,
                labelOf: (type) => type.label,
                helperText: draft.type.description,
                onChanged: controller.setType,
              ),
              AppTextField(
                key: const ValueKey('field_title'),
                label: Strings.fieldTitle,
                initialValue: draft.title,
                maxLength: AppConstants.titleMaxLength,
                errorText: state.errorFor(FormFieldKeys.title),
                onChanged: (value) =>
                    controller.updateDraft((d) => d.copyWith(title: value)),
              ),
              AppTextField(
                key: const ValueKey('field_subtitle'),
                label: Strings.fieldSubtitle,
                initialValue: draft.subtitle,
                maxLength: AppConstants.subtitleMaxLength,
                errorText: state.errorFor(FormFieldKeys.subtitle),
                onChanged: (value) =>
                    controller.updateDraft((d) => d.copyWith(subtitle: value)),
              ),
              AppTextField(
                key: const ValueKey('field_body'),
                label: Strings.fieldBody,
                initialValue: draft.body,
                maxLength: AppConstants.bodyMaxLength,
                minLines: 2,
                maxLines: 5,
                errorText: state.errorFor(FormFieldKeys.body),
                onChanged: (value) =>
                    controller.updateDraft((d) => d.copyWith(body: value)),
              ),
              if (draft.type == NotificationType.normal)
                AppTextField(
                  key: const ValueKey('field_image_url'),
                  label: Strings.fieldImageUrlOptional,
                  initialValue: draft.imageUrl,
                  keyboardType: TextInputType.url,
                  errorText: state.errorFor(FormFieldKeys.imageUrl),
                  onChanged: (value) => controller.updateDraft(
                    (d) => d.copyWith(imageUrl: value),
                  ),
                ),
            ],
          ),
          switch (draft.type) {
            NotificationType.normal => const SizedBox.shrink(),
            NotificationType.withOptions => const OptionsEditor(),
            NotificationType.withProgress => const ProgressFields(),
            NotificationType.advanced => const AdvancedFields(),
          },
          const AdditionalInfoEditor(),
          FormSection(
            title: Strings.sectionDelivery,
            children: [
              AppTextField(
                key: const ValueKey('field_delay'),
                label: Strings.fieldDelay,
                initialValue: draft.delaySeconds,
                numeric: true,
                helperText: Strings.fieldDelayHelper,
                errorText: state.errorFor(FormFieldKeys.delay),
                onChanged: (value) => controller.updateDraft(
                  (d) => d.copyWith(delaySeconds: value),
                ),
              ),
              LabeledDropdown<NotificationPriority>(
                key: const ValueKey('field_priority'),
                label: Strings.fieldPriority,
                value: draft.priority,
                items: NotificationPriority.values,
                labelOf: (priority) => priority.label,
                onChanged: (priority) => controller.updateDraft(
                  (d) => d.copyWith(priority: priority),
                ),
              ),
              SwitchListTile(
                key: const ValueKey('field_sound'),
                contentPadding: EdgeInsets.zero,
                title: const Text(Strings.fieldSound),
                subtitle: const Text(Strings.fieldSoundHelper),
                value: draft.soundEnabled,
                onChanged: (value) => controller.updateDraft(
                  (d) => d.copyWith(soundEnabled: value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
