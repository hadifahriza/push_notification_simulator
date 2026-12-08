import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/strings.dart';
import '../../../../services/providers.dart';
import '../../../notification_form/domain/models/notification_enums.dart';
import '../../domain/history_state.dart';
import '../../domain/notification_log_entry.dart';
import '../history_controller.dart';

/// Returns the color used for [status] in [scheme].
Color statusColor(NotificationStatus status, ColorScheme scheme) {
  return switch (status) {
    NotificationStatus.failed => scheme.error,
    NotificationStatus.warning => scheme.tertiary,
    NotificationStatus.cancelled => scheme.outline,
    NotificationStatus.scheduled ||
    NotificationStatus.inProgress => scheme.secondary,
    _ => scheme.primary,
  };
}

/// Returns the icon used for [status].
IconData statusIcon(NotificationStatus status) {
  return switch (status) {
    NotificationStatus.scheduled => Icons.schedule,
    NotificationStatus.sent => Icons.notifications_active_outlined,
    NotificationStatus.inProgress => Icons.downloading,
    NotificationStatus.tapped => Icons.touch_app_outlined,
    NotificationStatus.actionPressed => Icons.smart_button_outlined,
    NotificationStatus.replied => Icons.reply,
    NotificationStatus.completed => Icons.check_circle_outline,
    NotificationStatus.cancelled => Icons.cancel_outlined,
    NotificationStatus.warning => Icons.warning_amber,
    NotificationStatus.failed => Icons.error_outline,
  };
}

/// One notification in the history, expandable to show its events.
class HistoryRecordTile extends ConsumerWidget {
  /// Creates a tile for [record].
  const HistoryRecordTile({super.key, required this.record});

  /// The notification and its events.
  final HistoryRecord record;

  static final DateFormat _time = DateFormat.Hms();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final request = record.request;
    final status = record.latestStatus;
    final progress = ref.watch(
      activeProgressProvider.select((map) => map[request.id]),
    );
    final running = progress != null;
    final delayedProgress =
        request.type == NotificationType.withProgress &&
        status == NotificationStatus.scheduled;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          leading: status == null
              ? null
              : Icon(
                  statusIcon(status),
                  color: statusColor(status, theme.colorScheme),
                ),
          title: Text(
            request.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _Pill(text: request.type.label),
                  if (status != null)
                    _Pill(
                      text: status.label,
                      color: statusColor(status, theme.colorScheme),
                    ),
                  Text(
                    '${_time.format(record.lastActivity)} · '
                    '${Strings.historyEventCount(record.entries.length)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              if (running) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: progress.indeterminate
                            ? null
                            : progress.percent / 100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    if (!progress.indeterminate) ...[
                      const SizedBox(width: 8),
                      Text(
                        Strings.progressSubText(progress.percent),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ],
              if (running || delayedProgress)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: ValueKey('cancel_progress_${request.id}'),
                    onPressed: () => ref
                        .read(notificationSimulatorProvider)
                        .cancelProgress(request.id),
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text(Strings.historyCancelProgress),
                  ),
                ),
            ],
          ),
          children: [
            for (final entry in record.entries.reversed)
              _EntryRow(entry: entry, time: _time.format(entry.timestamp)),
          ],
        ),
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.time});

  final NotificationLogEntry entry;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = statusColor(entry.status, theme.colorScheme);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(statusIcon(entry.status), size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry.status.label} · $time',
                  style: theme.textTheme.labelMedium?.copyWith(color: color),
                ),
                const SizedBox(height: 2),
                SelectableText(entry.event, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = color ?? scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: foreground),
      ),
    );
  }
}
