import 'dart:convert';

class Task {
  final String id;
  final String projectId;
  final String name;

  const Task({
    required this.id,
    required this.projectId,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'name': name,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    projectId: json['projectId'],
    name: json['name'],
  );

  static List<Task> fromJsonList(String jsonString) {
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Task.fromJson(json)).toList();
  }

  static String toJsonList(List<Task> tasks) {
    final List<Map<String, dynamic>> jsonList = tasks.map((t) => t.toJson()).toList();
    return json.encode(jsonList);
  }
}
