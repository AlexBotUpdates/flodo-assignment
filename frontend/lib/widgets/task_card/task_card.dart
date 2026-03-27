import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/task.dart';
import '../../models/task_status.dart';
import '../../state/task_notifier.dart';
import '../../theme/flodo_theme.dart';
import '../status_badge.dart';
import '../highlight_text.dart';

class TaskCard extends ConsumerWidget {
  final Task task;
  final String searchQuery;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.searchQuery,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(taskNotifierProvider.notifier);
    final isBlocked = notifier.isEffectivelyBlocked(task);
    final dateLabel = DateFormat('MMM d, yyyy').format(task.dueDate);
    final isOverdue = task.dueDate.isBefore(DateTime.now()) &&
        task.status != TaskStatus.done;

    return Opacity(
      opacity: isBlocked ? 0.45 : 1.0,
      child: Card(
        child: InkWell(
          onTap: isBlocked ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top row ──────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: HighlightText(
                        text: task.title,
                        query: searchQuery,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              color: isBlocked
                                  ? FlodoTheme.onSurfaceVariant
                                  : FlodoTheme.onSurface,
                            ),
                      ),
                    ),
                    StatusBadge(status: task.status),
                  ],
                ),
                const SizedBox(height: 8),

                // ── Description ──────────────────────────
                if (task.description.isNotEmpty)
                  Text(
                    task.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                const SizedBox(height: 12),

                // ── Bottom row ───────────────────────────
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: isOverdue
                          ? Colors.red.shade600
                          : FlodoTheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      dateLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isOverdue
                                ? Colors.red.shade600
                                : FlodoTheme.outline,
                            fontWeight: isOverdue ? FontWeight.w600 : null,
                          ),
                    ),
                    if (isBlocked) ...[
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_outline,
                                size: 11, color: Colors.orange.shade700),
                            const SizedBox(width: 4),
                            Text(
                              'Blocked',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: Colors.orange.shade700),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const Spacer(),
                    GestureDetector(
                      onTap: onDelete,
                      child: Icon(Icons.delete_outline,
                          size: 18, color: FlodoTheme.outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
