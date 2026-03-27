import 'task_status.dart';

/// Mutable draft used for create/edit form persistence.
class DraftTask {
  String title;
  String description;
  DateTime? dueDate;
  TaskStatus status;
  String? blockedById;

  DraftTask({
    this.title = '',
    this.description = '',
    this.dueDate,
    this.status = TaskStatus.todo,
    this.blockedById,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'dueDate': dueDate?.toIso8601String(),
        'status': status.label,
        'blockedById': blockedById,
      };

  factory DraftTask.fromJson(Map<String, dynamic> json) => DraftTask(
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate'] as String)
            : null,
        status: json['status'] != null
            ? TaskStatus.fromLabel(json['status'] as String)
            : TaskStatus.todo,
        blockedById: json['blockedById'] as String?,
      );

  bool get isEmpty =>
      title.isEmpty && description.isEmpty && dueDate == null;
}
