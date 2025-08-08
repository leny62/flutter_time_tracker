import 'package:flutter/material.dart';

import '../dialogs/add_time_entry_dialog.dart';
import 'all_entries_screen.dart';
import 'grouped_by_projects_screen.dart';
import 'project_task_management_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Time Tracking'),
          actions: [
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProjectTaskManagementScreen(),
                  ),
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All Entries'),
              Tab(text: 'Grouped by Projects'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            AllEntriesScreen(),
            GroupedByProjectsScreen(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AddTimeEntryDialog(),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
