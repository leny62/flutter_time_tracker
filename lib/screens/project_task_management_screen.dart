import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../providers/time_entry_provider.dart';

class ProjectTaskManagementScreen extends StatefulWidget {
  const ProjectTaskManagementScreen({Key? key}) : super(key: key);

  @override
  State<ProjectTaskManagementScreen> createState() => _ProjectTaskManagementScreenState();
}

class _ProjectTaskManagementScreenState extends State<ProjectTaskManagementScreen> {
  final TextEditingController _projectController = TextEditingController();
  final TextEditingController _taskController = TextEditingController();
  String? _selectedProjectId;

  @override
  void dispose() {
    _projectController.dispose();
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Projects'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Consumer<TimeEntryProvider>(
            builder: (context, provider, _) {
              final projects = provider.projects;
              List<Task> filteredTasks = [];
              
              if (_selectedProjectId != null) {
                filteredTasks = provider.tasksForProject(_selectedProjectId!);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Add Project Section
                  const Text(
                    'Add Project',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _projectController,
                          decoration: const InputDecoration(
                            labelText: 'Project Name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          _addProject(context);
                        },
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Projects List
                  const Text(
                    'Projects',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  projects.isEmpty
                      ? const Text('No projects yet.')
                      : Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: projects.map((project) {
                            return FilterChip(
                              label: Text(project.name),
                              selected: _selectedProjectId == project.id,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedProjectId = selected ? project.id : null;
                                });
                              },
                              deleteIcon: const Icon(Icons.delete),
                              onDeleted: () {
                                _deleteProject(context, project.id);
                              },
                            );
                          }).toList(),
                        ),
                  
                  const SizedBox(height: 24),
                  
                  // Add Task Section
                  const Text(
                    'Add Task',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  if (projects.isEmpty)
                    const Text(
                      'Add a project before adding tasks.',
                      style: TextStyle(color: Colors.red),
                    )
                  else
                    Column(
                      children: [
                        // Project Dropdown
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            labelText: 'Select Project',
                            border: OutlineInputBorder(),
                          ),
                          value: _selectedProjectId,
                          items: projects.map((project) {
                            return DropdownMenuItem<String>(
                              value: project.id,
                              child: Text(project.name),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedProjectId = value;
                            });
                          },
                        ),
                        
                        const SizedBox(height: 16),
                        
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _taskController,
                                decoration: const InputDecoration(
                                  labelText: 'Task Name',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _selectedProjectId == null
                                  ? null
                                  : () {
                                      _addTask(context);
                                    },
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  
                  const SizedBox(height: 24),
                  
                  // Tasks List for Selected Project
                  const Text(
                    'Tasks',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  
                  if (_selectedProjectId == null)
                    const Text('Select a project to view its tasks.')
                  else if (filteredTasks.isEmpty)
                    const Text('No tasks for this project yet.')
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredTasks.length,
                      itemBuilder: (context, index) {
                        final task = filteredTasks[index];
                        return ListTile(
                          title: Text(task.name),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              _deleteTask(context, task.id);
                            },
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
  
  void _addProject(BuildContext context) {
    final name = _projectController.text.trim();
    if (name.isEmpty) return;

    final String id = const Uuid().v4();
    final project = Project(id: id, name: name);

    Provider.of<TimeEntryProvider>(context, listen: false).addProject(project);
    _projectController.clear();
    
    // Set this as the selected project
    setState(() {
      _selectedProjectId = id;
    });
  }
  
  void _deleteProject(BuildContext context, String id) {
    Provider.of<TimeEntryProvider>(context, listen: false).deleteProject(id);
    
    // Reset selected project if it was deleted
    if (_selectedProjectId == id) {
      setState(() {
        _selectedProjectId = null;
      });
    }
  }
  
  void _addTask(BuildContext context) {
    final name = _taskController.text.trim();
    if (name.isEmpty || _selectedProjectId == null) return;

    final String id = const Uuid().v4();
    final task = Task(id: id, projectId: _selectedProjectId!, name: name);

    Provider.of<TimeEntryProvider>(context, listen: false).addTask(task);
    _taskController.clear();
  }
  
  void _deleteTask(BuildContext context, String id) {
    Provider.of<TimeEntryProvider>(context, listen: false).deleteTask(id);
  }
}
