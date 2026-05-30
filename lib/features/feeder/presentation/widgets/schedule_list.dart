import 'package:cat_feeder/features/feeder/domain/entities/schedule.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_bloc.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_event.dart';
import 'package:cat_feeder/features/feeder/presentation/bloc/schedule/schedule_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ScheduleList extends StatelessWidget {
  const ScheduleList({super.key});

  Future<void> _addSchedule(BuildContext context) async {
    final picked = await showTimePicker(
        context: context, initialTime: TimeOfDay.now());
    if (picked == null || !context.mounted) return;

    final labelController = TextEditingController();
    final label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule Label'),
        content: TextField(
          controller: labelController,
          decoration: const InputDecoration(
              hintText: 'e.g., Morning Feed', border: OutlineInputBorder()),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, labelController.text),
              child: const Text('Add')),
        ],
      ),
    );
    if (label == null || label.isEmpty || !context.mounted) return;

    final now = DateTime.now();
    final scheduleTime =
        DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
    final id = 'schedule_${DateTime.now().millisecondsSinceEpoch}';
    context.read<ScheduleBloc>().add(ScheduleAdded(Schedule(
          id: id,
          time: scheduleTime.toString().substring(0, 16),
          isEnabled: true,
          label: label,
          createdAt: DateTime.now().toString().substring(0, 16),
        )));
  }

  Future<void> _confirmDelete(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Schedule'),
        content: const Text('Are you sure you want to delete this schedule?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ScheduleBloc>().add(ScheduleDeleted(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(Icons.schedule, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text('Feeding Schedules',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ]),
            IconButton.filled(
              onPressed: () => _addSchedule(context),
              icon: const Icon(Icons.add),
              tooltip: 'Add Schedule',
            ),
          ],
        ),
        const SizedBox(height: 12),
        BlocBuilder<ScheduleBloc, ScheduleState>(
          builder: (context, state) {
            if (state.schedules.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(children: [
                      Icon(Icons.event_busy, size: 48, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text('No schedules yet',
                          style: TextStyle(color: Colors.grey[600])),
                      const SizedBox(height: 4),
                      Text('Tap the + button to add one',
                          style:
                              TextStyle(color: Colors.grey[500], fontSize: 12)),
                    ]),
                  ),
                ),
              );
            }
            return Column(
              children: state.schedules.map((s) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: s.isEnabled
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Colors.grey[300],
                      child: Icon(Icons.alarm,
                          color: s.isEnabled
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey[600]),
                    ),
                    title: Text(s.label,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      s.time.length >= 16 ? s.time.substring(11) : s.time,
                      style: TextStyle(
                          color: s.isEnabled ? Colors.black87 : Colors.grey),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: s.isEnabled,
                          onChanged: (_) => context
                              .read<ScheduleBloc>()
                              .add(ScheduleToggled(s.id, !s.isEnabled)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          color: Colors.red[400],
                          onPressed: () => _confirmDelete(context, s.id),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
