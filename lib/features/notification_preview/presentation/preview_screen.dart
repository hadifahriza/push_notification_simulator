import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/strings.dart';
import '../../notification_form/presentation/notification_form_controller.dart';
import '../domain/notification_preview_data.dart';
import 'widgets/notification_preview_card.dart';

/// Provides the preview data, derived from the compose form in real time.
final notificationPreviewProvider = Provider<NotificationPreviewData>((ref) {
  final draft = ref.watch(
    notificationFormControllerProvider.select((state) => state.draft),
  );
  return NotificationPreviewData.fromDraft(draft);
});

/// Shows the notification being composed, updated as the form changes.
class PreviewScreen extends ConsumerStatefulWidget {
  /// Creates the screen.
  const PreviewScreen({super.key});

  @override
  ConsumerState<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends ConsumerState<PreviewScreen> {
  PreviewPlatform _platform = defaultTargetPlatform == TargetPlatform.iOS
      ? PreviewPlatform.ios
      : PreviewPlatform.android;

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(notificationPreviewProvider);
    final errorCount = ref.watch(
      notificationFormControllerProvider.select((state) => state.errors.length),
    );
    final theme = Theme.of(context);
    final isIos = _platform == PreviewPlatform.ios;

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.previewTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<PreviewPlatform>(
            segments: const [
              ButtonSegment(
                value: PreviewPlatform.android,
                icon: Icon(Icons.android),
                label: Text(Strings.previewAndroid),
              ),
              ButtonSegment(
                value: PreviewPlatform.ios,
                icon: Icon(Icons.phone_iphone),
                label: Text(Strings.previewIos),
              ),
            ],
            selected: {_platform},
            onSelectionChanged: (selection) =>
                setState(() => _platform = selection.first),
          ),
          const SizedBox(height: 16),
          _StatusChip(errorCount: errorCount),
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.tertiaryContainer,
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NotificationPreviewCard(
                    key: const ValueKey('preview_collapsed'),
                    data: data,
                    platform: _platform,
                    expanded: false,
                  ),
                  const SizedBox(height: 12),
                  NotificationPreviewCard(
                    key: const ValueKey('preview_expanded'),
                    data: data,
                    platform: _platform,
                  ),
                  if (data.groupKey != null && data.groupCount > 1) ...[
                    const SizedBox(height: 6),
                    _StackHint(count: data.groupCount),
                  ],
                ],
              ),
            ),
          ),
          if (isIos && data.actionLabels.isNotEmpty) ...[
            const SizedBox(height: 12),
            _Hint(Strings.previewIosActionsHint),
          ],
          if (isIos && data.showProgress) ...[
            const SizedBox(height: 12),
            _Hint(Strings.previewIosProgressHint),
          ],
          const SizedBox(height: 24),
          Text(Strings.previewDetails, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          _Detail(
            icon: Icons.schedule,
            text: Strings.previewDelivery(_deliveryText(data)),
          ),
          _Detail(
            icon: Icons.volume_up_outlined,
            text: Strings.previewPrioritySound(
              data.priority.label,
              data.soundEnabled,
            ),
          ),
          if (data.groupKey != null)
            _Detail(
              icon: Icons.layers_outlined,
              text: Strings.previewGroup(data.groupKey!, data.groupCount),
            ),
          if (data.payloadJson != null) ...[
            const SizedBox(height: 8),
            Text(Strings.previewPayload, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                data.payloadJson!,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _deliveryText(NotificationPreviewData data) {
    final scheduledAt = data.scheduledAt;
    if (scheduledAt != null) {
      return DateFormat.yMMMd().add_Hm().format(scheduledAt);
    }
    return data.delaySeconds > 0
        ? Strings.previewDeliveryDelay(data.delaySeconds)
        : Strings.previewDeliveryNow;
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.errorCount});

  final int errorCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ok = errorCount == 0;
    return Row(
      children: [
        Icon(
          ok ? Icons.check_circle_outline : Icons.error_outline,
          size: 18,
          color: ok ? scheme.primary : scheme.error,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            ok ? Strings.previewReady : Strings.previewErrorCount(errorCount),
            style: TextStyle(color: ok ? scheme.primary : scheme.error),
          ),
        ),
      ],
    );
  }
}

class _StackHint extends StatelessWidget {
  const _StackHint({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        for (var i = 1; i < count.clamp(2, 3); i++)
          Container(
            height: 6,
            margin: EdgeInsets.symmetric(horizontal: 12.0 * i),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh.withValues(alpha: 1 - i * 0.3),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
            ),
          ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
