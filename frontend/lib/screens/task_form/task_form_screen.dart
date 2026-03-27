import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../models/task.dart';
import '../../models/task_status.dart';
import '../../state/task_notifier.dart';
import '../../state/draft_notifier.dart';
import '../../theme/flodo_theme.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final Task? existingTask;
  const TaskFormScreen({super.key, this.existingTask});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  bool get _isEditing => widget.existingTask != null;
  bool _isSaving = false;

  // Edit-mode local state (doesn't use draft)
  late DateTime? _editDueDate;
  late TaskStatus _editStatus;
  late String? _editBlockedById;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final t = widget.existingTask!;
      _titleController.text = t.title;
      _descController.text = t.description;
      _editDueDate = t.dueDate;
      _editStatus = t.status;
      _editBlockedById = t.blockedById;
    } else {
      _restoreOrInitDraft();
    }
  }

  Future<void> _restoreOrInitDraft() async {
    final repo = ref.read(taskRepositoryProvider);
    final saved = await repo.loadDraft();
    if (saved != null && !saved.isEmpty) {
      ref.read(draftNotifierProvider.notifier).loadFrom(saved);
      if (mounted) {
        _titleController.text = saved.title;
        _descController.text = saved.description;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;

    if (!_isEditing) {
      final draft = ref.read(draftNotifierProvider);
      if (draft.dueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please pick a due date.')));
        return;
      }
    } else {
      if (_editDueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please pick a due date.')));
        return;
      }
    }

    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        await ref.read(taskNotifierProvider.notifier).updateTask(
              widget.existingTask!.copyWith(
                title: _titleController.text.trim(),
                description: _descController.text.trim(),
                dueDate: _editDueDate,
                status: _editStatus,
                blockedById: _editBlockedById,
                clearBlockedBy: _editBlockedById == null,
              ),
            );
      } else {
        final draft = ref.read(draftNotifierProvider);
        draft.title = _titleController.text.trim();
        draft.description = _descController.text.trim();
        await ref.read(taskNotifierProvider.notifier).createTask(draft);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _pickDate(BuildContext context) async {
    final initial = _isEditing
        ? (_editDueDate ?? DateTime.now())
        : (ref.read(draftNotifierProvider).dueDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: FlodoTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    if (_isEditing) {
      setState(() => _editDueDate = picked);
    } else {
      ref.read(draftNotifierProvider.notifier).setDueDate(picked);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Task> allTasks = ref.watch(taskNotifierProvider).hasValue
        ? ref.watch(taskNotifierProvider).value!
        : [];
    final draft = !_isEditing ? ref.watch(draftNotifierProvider) : null;

    final dueDate = _isEditing ? _editDueDate : draft?.dueDate;
    final status = _isEditing ? _editStatus : (draft?.status ?? TaskStatus.todo);
    final blockedById = _isEditing ? _editBlockedById : draft?.blockedById;

    // Exclude self from blockedBy options when editing
    final availableTasks = allTasks.where(
      (t) => t.id != widget.existingTask?.id,
    ).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'New Task'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ── Title ────────────────────────────────
            _SectionLabel('Title'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              onChanged: !_isEditing
                  ? (v) => ref.read(draftNotifierProvider.notifier).setTitle(v)
                  : null,
              decoration: const InputDecoration(hintText: 'Task title…'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 20),

            // ── Description ───────────────────────────
            _SectionLabel('Description'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              onChanged: !_isEditing
                  ? (v) => ref.read(draftNotifierProvider.notifier).setDescription(v)
                  : null,
              decoration:
                  const InputDecoration(hintText: 'Add details…', alignLabelWithHint: true),
            ),
            const SizedBox(height: 20),

            // ── Due Date ─────────────────────────────
            _SectionLabel('Due Date'),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => _pickDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: FlodoTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 18, color: FlodoTheme.outline),
                    const SizedBox(width: 12),
                    Text(
                      dueDate != null
                          ? DateFormat('MMMM d, yyyy').format(dueDate)
                          : 'Select a date',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: dueDate != null
                                ? FlodoTheme.onSurface
                                : FlodoTheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Status ────────────────────────────────
            _SectionLabel('Status'),
            const SizedBox(height: 6),
            DropdownButtonFormField<TaskStatus>(
              initialValue: status,
              decoration: const InputDecoration(),
              dropdownColor: FlodoTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              onChanged: (v) {
                if (v == null) return;
                if (_isEditing) {
                  setState(() => _editStatus = v);
                } else {
                  ref.read(draftNotifierProvider.notifier).setStatus(v);
                }
              },
              items: TaskStatus.values
                  .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                  .toList(),
            ),
            const SizedBox(height: 20),

            // ── Blocked By ────────────────────────────
            _SectionLabel('Blocked By (optional)'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String?>(
              initialValue: blockedById,
              decoration: const InputDecoration(hintText: 'None'),
              dropdownColor: FlodoTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              onChanged: (v) {
                if (_isEditing) {
                  setState(() => _editBlockedById = v);
                } else {
                  ref.read(draftNotifierProvider.notifier).setBlockedById(v);
                }
              },
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('None')),
                ...availableTasks.map(
                  (t) => DropdownMenuItem<String?>(value: t.id, child: Text(t.title)),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // ── Save Button ───────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(_isEditing ? 'Update Task' : 'Create Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: FlodoTheme.onSurfaceVariant,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
      );
}
