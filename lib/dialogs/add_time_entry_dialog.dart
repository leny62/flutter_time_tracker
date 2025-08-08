import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';
import '../providers/time_entry_provider.dart';
import '../utils/time_utils.dart';

class AddTimeEntryDialog extends StatefulWidget {
  const AddTimeEntryDialog({Key? key}) : super(key: key);

  @override
  State<AddTimeEntryDialog> createState() => _AddTimeEntryDialogState();
}

class _AddTimeEntryDialogState extends State<AddTimeEntryDialog> {
  final TextEditingController _descriptionController = TextEditingController();
  
  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();
  
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 30);
  
  int get _startMinutes => _startTime.hour * 60 + _startTime.minute;
  int get _endMinutes => _endTime.hour * 60 + _endTime.minute;
  
  bool get _isValid => 
      _selectedProjectId != null && 
      _selectedTaskId != null && 
      _endMinutes > _startMinutes;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TimeEntryProvider>(context);
    final projects = provider.projects;
    
    List<Task> availableTasks = [];
    if (_selectedProjectId != null) {
      availableTasks = provider.tasksForProject(_selectedProjectId!);
    }

    return AlertDialog(
      title: const Text('Add Time Entry'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (projects.isEmpty) ...[
              const Text(
                'Please add projects and tasks first via the menu',
                style: TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
            ],
            
            // Project dropdown
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Project'),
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
                  _selectedTaskId = null; // Reset task when project changes
                });
              },
            ),
            
            const SizedBox(height: 16),
            
            // Task dropdown (filtered by project)
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Task'),
              value: _selectedTaskId,
              items: availableTasks.map((task) {
                return DropdownMenuItem<String>(
                  value: task.id,
                  child: Text(task.name),
                );
              }).toList(),
              onChanged: _selectedProjectId == null
                  ? null
                  : (value) {
                      setState(() {
                        _selectedTaskId = value;
                      });
                    },
            ),
            
            const SizedBox(height: 16),
            
            // Description
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'What did you work on?',
              ),
              maxLines: 3,
              minLines: 1,
            ),
            
            const SizedBox(height: 16),
            
            // Date picker
            Row(
              children: [
                const Text('Date: '),
                TextButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() {
                        _selectedDate = date;
                      });
                    }
                  },
                  child: Text(
                    '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Time pickers
            Row(
              children: [
                const Text('Start: '),
                TextButton(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _startTime,
                    );
                    if (time != null) {
                      setState(() {
                        _startTime = time;
                      });
                    }
                  },
                  child: Text(minutesToHhMm(_startMinutes)),
                ),
                const SizedBox(width: 16),
                const Text('End: '),
                TextButton(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _endTime,
                    );
                    if (time != null) {
                      setState(() {
                        _endTime = time;
                      });
                    }
                  },
                  child: Text(minutesToHhMm(_endMinutes)),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Duration preview
            if (_endMinutes > _startMinutes)
              Text(
                'Duration: ${formatMinutes(_endMinutes - _startMinutes)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            
            if (_endMinutes <= _startMinutes)
              const Text(
                'End time must be after start time',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: !_isValid
              ? null
              : () {
                  _saveEntry(context);
                },
          child: const Text('Save'),
        ),
      ],
    );
  }
  
  void _saveEntry(BuildContext context) {
    if (_selectedProjectId == null || _selectedTaskId == null) {
      return;
    }

    if (_endMinutes <= _startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End time must be after start time.'),
        ),
      );
      return;
    }

    // Generate a UUID for the entry
    final String id = const Uuid().v4();

    final entry = TimeEntry(
      id: id,
      projectId: _selectedProjectId!,
      taskId: _selectedTaskId!,
      description: _descriptionController.text,
      date: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
      startMinutes: _startMinutes,
      endMinutes: _endMinutes,
    );

    Provider.of<TimeEntryProvider>(context, listen: false).addEntry(entry);
    Navigator.of(context).pop();
  }
}
