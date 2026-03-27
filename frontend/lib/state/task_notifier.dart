import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/task_status.dart';
import '../models/draft_task.dart';
import '../services/task_repository.dart';
import 'draft_notifier.dart';

const _uuid = Uuid();

// ──────────────────────────────────────────────
// Task List State
// ──────────────────────────────────────────────
class TaskNotifier extends AsyncNotifier<List<Task>> {
  TaskRepository get _repo => ref.read(taskRepositoryProvider);

  @override
  Future<List<Task>> build() => _repo.loadTasks();

  // ── Create ──────────────────────────────────
  Future<void> createTask(DraftTask draft) async {
    state = const AsyncLoading();
    try {
      final tempId = _uuid.v4();
      final created = await _repo.createTaskFromDraft(tempId, draft);
      final current = state.hasValue ? state.value! : [];
      state = AsyncData([...current, created]);
      ref.read(draftNotifierProvider.notifier).reset();
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  // ── Update ──────────────────────────────────
  Future<void> updateTask(Task updated) async {
    state = const AsyncLoading();
    try {
      final saved = await _repo.updateTask(updated);
      final List<Task> current = state.hasValue ? state.value! : [];
      state = AsyncData(<Task>[
        ...current.map((t) => t.id == saved.id ? saved : t),
      ]);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  // ── Delete ──────────────────────────────────
  Future<void> deleteTask(String id) async {
    try {
      await _repo.deleteTask(id);
      final List<Task> current = state.hasValue ? state.value! : [];
      state = AsyncData(<Task>[
        ...current
            .where((t) => t.id != id)
            .map((t) => t.blockedById == id
                ? t.copyWith(clearBlockedBy: true)
                : t),
      ]);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  // ── Helper ──────────────────────────────────
  bool isEffectivelyBlocked(Task task) {
    final List<Task> tasks = state.hasValue ? state.value! : [];
    if (task.blockedById == null) return false;
    final blocker = tasks.where((t) => t.id == task.blockedById).firstOrNull;
    if (blocker == null) return false;
    return blocker.status != TaskStatus.done;
  }
}

final taskNotifierProvider =
    AsyncNotifierProvider<TaskNotifier, List<Task>>(TaskNotifier.new);

// ──────────────────────────────────────────────
// Search & Filter providers
// ──────────────────────────────────────────────
class _SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

class _StatusFilterNotifier extends Notifier<TaskStatus?> {
  @override
  TaskStatus? build() => null;
  void set(TaskStatus? v) => state = v;
}

final searchQueryProvider =
    NotifierProvider<_SearchQueryNotifier, String>(_SearchQueryNotifier.new);

final statusFilterProvider =
    NotifierProvider<_StatusFilterNotifier, TaskStatus?>(_StatusFilterNotifier.new);

final filteredTasksProvider = Provider<List<Task>>((ref) {
  final asyncTasks = ref.watch(taskNotifierProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final statusFilter = ref.watch(statusFilterProvider);

  return asyncTasks.when(
    data: (tasks) {
      return tasks.where((t) {
        final matchesQuery =
            query.isEmpty || t.title.toLowerCase().contains(query);
        final matchesStatus =
            statusFilter == null || t.status == statusFilter;
        return matchesQuery && matchesStatus;
      }).toList();
    },
    loading: () => [],
    error: (_, _) => [],
  );
});
