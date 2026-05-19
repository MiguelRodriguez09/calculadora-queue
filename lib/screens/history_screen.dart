import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/history_item.dart';
import '../models/queue_models.dart';
import '../state/app_state.dart';
import '../utils/formatters.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  static const routeName = '/history';

  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<AppState>().history;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de calculos'),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmClear(context),
            ),
        ],
      ),
      body: history.isEmpty
          ? const Center(
              child: Text('Aun no hay calculos guardados.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final item = history[index];
                return _HistoryTile(item: item);
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: history.length,
            ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Limpiar historial'),
          content: const Text('Se eliminaran todos los registros guardados.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                context.read<AppState>().clearHistory();
                Navigator.pop(context);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final HistoryItem item;

  const _HistoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.id),
      background: Container(
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => context.read<AppState>().removeHistory(item.id),
      child: Card(
        child: ListTile(
          title: Text(
            item.input.model == QueueModelType.mm1 ? 'M/M/1' : 'M/M/S',
          ),
          subtitle: Text('${formatDate(item.timestamp)} · ${item.input.describe()}'),
          trailing: Text(formatPercent(item.result.utilization)),
          onTap: () {
            Navigator.pushNamed(
              context,
              ResultScreen.routeName,
              arguments: ResultScreenArgs(historyItem: item),
            );
          },
        ),
      ),
    );
  }
}
