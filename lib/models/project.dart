import 'dart:convert';

class Project {
  final String id;
  final String name;

  const Project({
    required this.id,
    required this.name,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'],
    name: json['name'],
  );

  static List<Project> fromJsonList(String jsonString) {
    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => Project.fromJson(json)).toList();
  }

  static String toJsonList(List<Project> projects) {
    final List<Map<String, dynamic>> jsonList = projects.map((p) => p.toJson()).toList();
    return json.encode(jsonList);
  }
}
