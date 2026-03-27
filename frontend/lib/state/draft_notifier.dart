import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/draft_task.dart';
import '../services/task_repository.dart';

// ──────────────────────────────────────────────
// Repository Provider
// ──────────────────────────────────────────────
final taskRepositoryProvider = Provider<TaskRepository>((_) => TaskRepository());

// ──────────────────────────────────────────────
// Draft Notifier
// ──────────────────────────────────────────────
class DraftNotifier extends Notifier<DraftTask> {
  @override
  DraftTask build() => DraftTask();

  void setTitle(String v) {
    state.title = v;
    _persist();
  }

  void setDescription(String v) {
    state.description = v;
    _persist();
  }

  void setDueDate(DateTime? v) {
    state.dueDate = v;
    _persist();
  }

  void setStatus(dynamic v) {
    state.status = v;
    _persist();
  }

  void setBlockedById(String? v) {
    state.blockedById = v;
    _persist();
  }

  void loadFrom(DraftTask draft) {
    state = draft;
  }

  void reset() {
    state = DraftTask();
    ref.read(taskRepositoryProvider).clearDraft();
  }

  void _persist() {
    ref.read(taskRepositoryProvider).saveDraft(state);
    // trigger rebuild by reassigning
    state = state;
  }
}

final draftNotifierProvider = NotifierProvider<DraftNotifier, DraftTask>(DraftNotifier.new);
