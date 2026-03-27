import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/task.dart';

/// Communicates with the FastAPI backend.
class ApiService {
  static const String baseUrl = 'http://localhost:8000';

  // ── GET /tasks ────────────────────────────────
  Future<List<Task>> fetchTasks() async {
    final response = await http.get(Uri.parse('$baseUrl/tasks'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load tasks: ${response.body}');
    }
    final List<dynamic> decoded = jsonDecode(response.body);
    return decoded
        .map((e) => Task.fromApiJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── POST /tasks ───────────────────────────────
  Future<Task> createTask(Task task) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toApiJson()),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to create task: ${response.body}');
    }
    return Task.fromApiJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  // ── PUT /tasks/:id ────────────────────────────
  Future<Task> updateTask(Task task) async {
    final response = await http.put(
      Uri.parse('$baseUrl/tasks/${task.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(task.toApiJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update task: ${response.body}');
    }
    return Task.fromApiJson(
        jsonDecode(response.body) as Map<String, dynamic>);
  }

  // ── DELETE /tasks/:id ─────────────────────────
  Future<void> deleteTask(String id) async {
    final response =
        await http.delete(Uri.parse('$baseUrl/tasks/$id'));
    if (response.statusCode != 204) {
      throw Exception('Failed to delete task: ${response.body}');
    }
  }
}
