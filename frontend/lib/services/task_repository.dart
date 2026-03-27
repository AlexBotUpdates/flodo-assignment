import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/draft_task.dart';
import 'api_service.dart';

class TaskRepository {
  static const _draftKey = 'flodo_draft';

  final ApiService _api = ApiService();

  // ──────────────────────────────────────────────
  // Tasks CRUD  — delegates to API
  // ──────────────────────────────────────────────

  Future<List<Task>> loadTasks() => _api.fetchTasks();

  Future<Task> createTaskFromDraft(String id, DraftTask draft) {
    final task = Task(
      id: id,
      title: draft.title,
      description: draft.description,
      dueDate: draft.dueDate!,
      status: draft.status,
      blockedById: draft.blockedById,
    );
    return _api.createTask(task);
  }

  Future<Task> updateTask(Task task) => _api.updateTask(task);

  Future<void> deleteTask(String id) => _api.deleteTask(id);

  // ──────────────────────────────────────────────
  // Draft Persistence (local only)
  // ──────────────────────────────────────────────

  Future<DraftTask?> loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null) return null;
    return DraftTask.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveDraft(DraftTask draft) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_draftKey, jsonEncode(draft.toJson()));
  }

  Future<void> clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
  }
}
