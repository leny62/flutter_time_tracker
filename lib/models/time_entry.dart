import 'dart:convert';

class TimeEntry {
  final String id;
  final String projectId;
  final String taskId;
  final String description;
  final DateTime date;
  final int startMinutes;
  final int endMinutes;

  const TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.description,
    required this.date,
    required this.startMinutes,
    required this.endMinutes,
  });

  int get totalMinutes => endMinutes > startMinutes ? endMinutes - startMinutes : 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'projectId': projectId,
    'taskId': taskId,
    'description': description,
    'date': date.toIso8601String().split('T')[0],
    'startMinutes': startMinutes,
    'endMinutes': endMinutes,
  };

  factory TimeEntry.fromJson(Map<String, dynamic> json) {
    final dateStr = json['date'];
    final List<String> dateParts = dateStr.split('-');
    final date = DateTime(
      int.parse(dateParts[0]), 
      int.parse(dateParts[1]), 
      int.parse(dateParts[2]),
    );
    
    return TimeEntry(
      id: json['id'],
      projectId: json['projectId'],
      taskId: json['taskId'],
      description: json['description'],
      date: date,
      startMinutes: json['startMinutes'],
      endMinutes: json['endMinutes'],
    );
  }

  static List<TimeEntry> fromJsonList(String jsonString) {
    if (jsonString.isEmpty) return [];
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => TimeEntry.fromJson(json)).toList();
  }

  static String toJsonList(List<TimeEntry> entries) {
    final List<Map<String, dynamic>> jsonList = entries.map((e) => e.toJson()).toList();
    return json.encode(jsonList);
  }
}
