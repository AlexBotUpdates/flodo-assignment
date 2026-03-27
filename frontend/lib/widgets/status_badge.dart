import 'package:flutter/material.dart';
import '../../models/task_status.dart';
import '../../theme/flodo_theme.dart';

class StatusBadge extends StatelessWidget {
  final TaskStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      TaskStatus.todo => (
          FlodoTheme.statusTodoContainer,
          FlodoTheme.statusTodo,
          status.label
        ),
      TaskStatus.inProgress => (
          FlodoTheme.statusInProgressContainer,
          FlodoTheme.statusInProgress,
          status.label
        ),
      TaskStatus.done => (
          FlodoTheme.statusDoneContainer,
          FlodoTheme.statusDone,
          status.label
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}
