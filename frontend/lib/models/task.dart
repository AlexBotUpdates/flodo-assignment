import 'task_status.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final String? blockedById; // optional id of another Task

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.status,
    this.blockedById,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    String? blockedById,
    bool clearBlockedBy = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      blockedById: clearBlockedBy ? null : (blockedById ?? this.blockedById),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'dueDate': dueDate.toIso8601String(),
        'status': status.label,
        'blockedById': blockedById,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        status: TaskStatus.fromLabel(json['status'] as String),
        blockedById: json['blockedById'] as String?,
      );

  /// For communicating with the FastAPI backend (snake_case).
  Map<String, dynamic> toApiJson() => {
        'title': title,
        'description': description,
        'due_date': dueDate.toIso8601String().split('T').first,
        'status': status.label,
        'blocked_by_id': blockedById,
      };

  factory Task.fromApiJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        dueDate: DateTime.parse(json['due_date'] as String),
        status: TaskStatus.fromLabel(json['status'] as String),
        blockedById: json['blocked_by_id'] as String?,
      );
}
