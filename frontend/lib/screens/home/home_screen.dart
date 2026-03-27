import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/task_status.dart';
import '../../state/task_notifier.dart';
import '../../theme/flodo_theme.dart';
import '../../widgets/task_card/task_card.dart';
import '../../widgets/empty_state.dart';
import '../task_form/task_form_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(searchQueryProvider.notifier).set(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(taskNotifierProvider);
    final filteredTasks = ref.watch(filteredTasksProvider);
    final statusFilter = ref.watch(statusFilterProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      backgroundColor: FlodoTheme.surface,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────
          SliverAppBar(
            expandedHeight: 110,
            floating: true,
            snap: true,
            pinned: false,
            backgroundColor: FlodoTheme.surface,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              title: Text(
                'Flodo',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 28,
                      color: FlodoTheme.primary,
                    ),
              ),
              collapseMode: CollapseMode.pin,
            ),
          ),

          // ── Search + Filter ───────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  // Search bar
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search by title…',
                      prefixIcon: const Icon(Icons.search, size: 20,
                          color: FlodoTheme.outline),
                      suffixIcon: searchQuery.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                ref.read(searchQueryProvider.notifier).set('');
                              },
                              child: const Icon(Icons.close, size: 18,
                                  color: FlodoTheme.outline),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Filter row
                  _FilterRow(current: statusFilter),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // ── Task Count ────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: tasksAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (tasks) => Text(
                  '${filteredTasks.length} task${filteredTasks.length == 1 ? '' : 's'}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: FlodoTheme.outline),
                ),
              ),
            ),
          ),

          // ── Task List ─────────────────────────────
          tasksAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off_rounded, size: 48,
                          color: FlodoTheme.outline),
                      const SizedBox(height: 16),
                      Text(
                        'Could not connect to server',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(color: FlodoTheme.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Make sure the backend is running on port 8000.',
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () =>
                            ref.invalidate(taskNotifierProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            data: (_) {
              if (filteredTasks.isEmpty) {
                return SliverFillRemaining(
                  child: EmptyState(
                    message: searchQuery.isNotEmpty
                        ? 'No results for "$searchQuery"'
                        : 'No tasks yet',
                    subtitle: searchQuery.isNotEmpty
                        ? null
                        : 'Tap + to create your first task',
                  ),
                );
              }
              return SliverAnimatedList(
                initialItemCount: filteredTasks.length,
                itemBuilder: (ctx, index, animation) {
                  if (index >= filteredTasks.length) return const SizedBox();
                  final task = filteredTasks[index];
                  return SizeTransition(
                    sizeFactor: animation,
                    child: TaskCard(
                      task: task,
                      searchQuery: searchQuery,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => TaskFormScreen(existingTask: task),
                        ),
                      ),
                      onDelete: () => _confirmDelete(context, task.id, task.title),
                    ),
                  );
                },
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const TaskFormScreen()),
        ),
        backgroundColor: FlodoTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, String id, String title) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete task?'),
        content: Text('Delete "$title"? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete',
                style: TextStyle(color: Colors.red.shade600)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      ref.read(taskNotifierProvider.notifier).deleteTask(id);
    }
  }
}

// ──────────────────────────────────────────────
// Filter Row
// ──────────────────────────────────────────────
class _FilterRow extends ConsumerWidget {
  final TaskStatus? current;
  const _FilterRow({required this.current});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = <TaskStatus?>[null, ...TaskStatus.values];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((status) {
          final isSelected = current == status;
          final label = status?.label ?? 'All';
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) =>
                  ref.read(statusFilterProvider.notifier).set(status),
              selectedColor: FlodoTheme.primary,
              backgroundColor: FlodoTheme.surfaceContainerHigh,
              labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected ? Colors.white : FlodoTheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              showCheckmark: false,
            ),
          );
        }).toList(),
      ),
    );
  }
}
