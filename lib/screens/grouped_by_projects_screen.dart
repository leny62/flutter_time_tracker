import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/time_entry_provider.dart';
import '../utils/time_utils.dart';

class GroupedByProjectsScreen extends StatelessWidget {
  const GroupedByProjectsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, _) {
        final projects = provider.projects;
        
        if (projects.isEmpty) {
          return const Center(
            child: Text('No projects yet. Add some from the menu.'),
          );
        }

        return ListView.builder(
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            final totalMinutes = provider.totalMinutesForProject(project.id);
            final entryCount = provider.entriesCountForProject(project.id);
            
            return ListTile(
              title: Text(project.name),
              subtitle: Text(
                'Total: ${formatMinutes(totalMinutes)} • $entryCount entries',
              ),
            );
          },
        );
      },
    );
  }
}
