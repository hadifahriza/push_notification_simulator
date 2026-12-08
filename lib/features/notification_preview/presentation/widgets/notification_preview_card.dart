import 'package:material_ui/material_ui.dart';

import '../../../../core/strings.dart';
import '../../domain/notification_preview_data.dart';

/// The visual style of the preview.
enum PreviewPlatform {
  /// Android notification shade style.
  android,

  /// iOS banner style.
  ios,
}

/// Renders [data] as an Android- or iOS-style notification.
///
/// This is an approximation for quick feedback. The real look depends on
/// the device, OS version and theme.
class NotificationPreviewCard extends StatelessWidget {
  /// Creates a preview of [data] in [platform] style. [expanded] shows the
  /// expanded state (long text, big picture and buttons).
  const NotificationPreviewCard({
    super.key,
    required this.data,
    required this.platform,
    this.expanded = true,
  });

  /// What to show.
  final NotificationPreviewData data;

  /// Which platform style to use.
  final PreviewPlatform platform;

  /// Whether the expanded state is shown.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isIos = platform == PreviewPlatform.ios;
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(isIos ? 22 : 16);
    final background = isIos
        ? scheme.surfaceContainerHighest.withValues(alpha: 0.92)
        : scheme.surfaceContainerHigh;

    return Material(
      color: background,
      borderRadius: radius,
      elevation: isIos ? 0 : 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(data: data, isIos: isIos),
            const SizedBox(height: 8),
            _Content(data: data, isIos: isIos, expanded: expanded),
            if (data.showProgress) ...[
              const SizedBox(height: 10),
              if (isIos)
                Text(
                  data.indeterminate
                      ? Strings.progressBodyIndeterminate('').trim()
                      : Strings.progressBodyPercent('', 40).trim(),
                  style: theme.textTheme.bodySmall,
                )
              else
                LinearProgressIndicator(
                  value: data.indeterminate ? null : 0.4,
                  borderRadius: BorderRadius.circular(4),
                ),
            ],
            if (expanded && data.imageUrl != null && !data.showImageAsThumbnail)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _PreviewImage(url: data.imageUrl!, height: 160),
              ),
            if (expanded) _Actions(data: data, isIos: isIos),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.data, required this.isIos});

  final NotificationPreviewData data;
  final bool isIos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      children: [
        Container(
          width: isIos ? 22 : 18,
          height: isIos ? 22 : 18,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(isIos ? 6 : 9),
          ),
          child: Icon(
            Icons.notifications,
            size: 12,
            color: theme.colorScheme.onPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            isIos
                ? Strings.appName.toUpperCase()
                : [
                    Strings.appName,
                    if (data.subtitle != null) data.subtitle!,
                    Strings.previewNow,
                  ].join(' · '),
            style: small,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (isIos) ...[const Spacer(), Text(Strings.previewNow, style: small)],
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.data,
    required this.isIos,
    required this.expanded,
  });

  final NotificationPreviewData data;
  final bool isIos;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = expanded ? data.expandedBody : data.body;
    final thumbnail = data.imageUrl != null && data.showImageAsThumbnail;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isIos && data.subtitle != null)
                Text(data.subtitle!, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(
                text,
                style: theme.textTheme.bodyMedium,
                maxLines: expanded ? null : 2,
                overflow: expanded ? null : TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (thumbnail || (!expanded && data.imageUrl != null)) ...[
          const SizedBox(width: 12),
          _PreviewImage(url: data.imageUrl!, height: 48, width: 48),
        ],
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.data, required this.isIos});

  final NotificationPreviewData data;
  final bool isIos;

  @override
  Widget build(BuildContext context) {
    final labels = [
      ...data.actionLabels,
      if (data.showReply) Strings.replyAction,
      if (data.showProgress && !isIos) Strings.cancelAction,
    ];
    if (labels.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

    if (isIos) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          children: [
            for (final label in labels)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.showReply)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: theme.colorScheme.surfaceContainerHighest,
                ),
                child: Text(
                  Strings.previewReplyPlaceholder,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          Wrap(
            spacing: 4,
            children: [
              for (final label in labels)
                TextButton(onPressed: null, child: Text(label.toUpperCase())),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewImage extends StatelessWidget {
  const _PreviewImage({required this.url, required this.height, this.width});

  final String url;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: height,
          width: width ?? double.infinity,
          color: scheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: width == null
              ? const Text(Strings.previewImageError)
              : const Icon(Icons.broken_image_outlined),
        ),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(
                height: height,
                width: width ?? double.infinity,
                color: scheme.surfaceContainerHighest,
              ),
      ),
    );
  }
}
