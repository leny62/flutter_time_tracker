import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/task.dart';
import '../models/time_entry.dart';

class TimeEntryProvider extends ChangeNotifier {
  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<TimeEntry> _entries = [];
  bool _ready = false;

  // Unmodifiable views
  List<Project> get projects => List.unmodifiable(_projects);
  List<Task> get tasks => List.unmodifiable(_tasks);
  List<TimeEntry> get entries => List.unmodifiable(_entries);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    await _loadAll(prefs);
    _ready = true;
    notifyListeners();
  }

  Future<void> _loadAll(SharedPreferences prefs) async {
    final projectsJson = prefs.getString('projects') ?? '[]';
    final tasksJson = prefs.getString('tasks') ?? '[]';
    final entriesJson = prefs.getString('entries') ?? '[]';

    _projects = Project.fromJsonList(projectsJson);
    _tasks = Task.fromJsonList(tasksJson);
    _entries = TimeEntry.fromJsonList(entriesJson);
  }

  Future<void> _persist() async {
    if (!_ready) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('projects', Project.toJsonList(_projects));
    await prefs.setString('tasks', Task.toJsonList(_tasks));
    await prefs.setString('entries', TimeEntry.toJsonList(_entries));
  }

  Future<void> addProject(Project project) async {
    _projects.add(project);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteProject(String id) async {
    // Cascade delete tasks and entries
    _tasks.removeWhere((task) => task.projectId == id);
    _entries.removeWhere((entry) => entry.projectId == id);
    _projects.removeWhere((project) => project.id == id);
    
    await _persist();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    // Cascade delete entries
    _entries.removeWhere((entry) => entry.taskId == id);
    _tasks.removeWhere((task) => task.id == id);
    
    await _persist();
    notifyListeners();
  }

  Future<void> addEntry(TimeEntry entry) async {
    _entries.add(entry);
    await _persist();
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((entry) => entry.id == id);
    await _persist();
    notifyListeners();
  }

  // Helper methods
  List<Task> tasksForProject(String projectId) {
    return _tasks.where((task) => task.projectId == projectId).toList();
  }

  int totalMinutesForProject(String projectId) {
    return _entries
        .where((entry) => entry.projectId == projectId)
        .fold(0, (sum, entry) => sum + entry.totalMinutes);
  }

  int entriesCountForProject(String projectId) {
    return _entries.where((entry) => entry.projectId == projectId).length;
  }
}
