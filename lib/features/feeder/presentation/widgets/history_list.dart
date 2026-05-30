import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/history/history_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryList extends StatelessWidget {
  const HistoryList({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(Icons.history, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text('Feeding History',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 12),
        BlocBuilder<HistoryBloc, HistoryState>(
          builder: (context, state) {
            if (state.events.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(children: [
                      Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text('No feeding history yet',
                          style: TextStyle(color: Colors.grey[600])),
                    ]),
                  ),
                ),
              );
            }
            final count = state.events.length > 10 ? 10 : state.events.length;
            return Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: count,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final log = state.events[index];
                  final success = log.status == 'Success';
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          success ? Colors.green[100] : Colors.red[100],
                      child: Icon(success ? Icons.check : Icons.error_outline,
                          color: success ? Colors.green : Colors.red),
                    ),
                    title: Text(log.label ?? log.action,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text(log.timestamp),
                    trailing: Chip(
                      label: Text(log.action,
                          style: const TextStyle(fontSize: 11)),
                      backgroundColor: log.action.contains('Manual')
                          ? Colors.blue[100]
                          : Colors.orange[100],
                      visualDensity: VisualDensity.compact,
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}
