import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/time_entry.dart';
import '../models/project.dart';
import '../models/task.dart';
import '../providers/time_entry_provider.dart';
import '../utils/time_utils.dart';

class AllEntriesScreen extends StatelessWidget {
  const AllEntriesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, _) {
        final entries = provider.entries;
        
        if (entries.isEmpty) {
          return const Center(
            child: Text('No time entries yet. Add one using the + button.'),
          );
        }

        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final project = provider.projects.firstWhere(
              (p) => p.id == entry.projectId,
              orElse: () => const Project(id: '', name: 'Unknown Project'),
            );
            final task = provider.tasks.firstWhere(
              (t) => t.id == entry.taskId,
              orElse: () => const Task(id: '', projectId: '', name: 'Unknown Task'),
            );

            return ListTile(
              isThreeLine: true,
              title: Text('${project.name} • ${task.name}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.description.isNotEmpty 
                      ? entry.description 
                      : '(No description)'),
                  Text(
                    '${entry.date.year}-${entry.date.month.toString().padLeft(2, '0')}-${entry.date.day.toString().padLeft(2, '0')} | ${minutesRangeLabel(entry.startMinutes, entry.endMinutes)} | ${formatMinutes(entry.totalMinutes)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () {
                  provider.deleteEntry(entry.id);
                },
              ),
            );
          },
        );
      },
    );
  }
}
