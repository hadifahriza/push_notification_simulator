import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/strings.dart';
import 'history_controller.dart';
import 'widgets/history_record_tile.dart';

/// Shows a confirmation dialog and clears the history when confirmed.
///
/// Returns `true` when the history was cleared.
Future<bool> confirmAndClearHistory(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text(Strings.historyClearConfirmTitle),
      content: const Text(Strings.historyClearConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(Strings.dialogCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text(Strings.confirmClear),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  ref.read(historyControllerProvider.notifier).clear();
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(Strings.historyCleared)));
  }
  return true;
}

/// Lists sent notifications with their status and events.
class HistoryScreen extends ConsumerWidget {
  /// Creates the screen.
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.historyTitle),
        actions: [
          IconButton(
            key: const ValueKey('button_clear_history'),
            tooltip: Strings.historyClear,
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: history.isEmpty
                ? null
                : () => confirmAndClearHistory(context, ref),
          ),
        ],
      ),
      body: history.isEmpty
          ? const _EmptyHistory()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: history.records.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final record = history.records[index];
                return HistoryRecordTile(
                  key: ValueKey(record.request.id),
                  record: record,
                );
              },
            ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(Strings.historyEmptyTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              Strings.historyEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
