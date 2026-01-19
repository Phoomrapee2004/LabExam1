import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../providers/theme_provider.dart';
import '../models/routine.dart';
import 'routine_detail_screen.dart';
import 'edit_routine_screen.dart';
import '../widgets/animated_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red.shade600;
      case 'Medium':
        return Colors.orange.shade600;
      default:
        return Colors.green.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final theme = Provider.of<ThemeProvider>(context);
    final routines = provider.routines;
    final filtered = _query.isEmpty
        ? routines
        : routines.where((r) => r.title.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Routine Manager'),
        automaticallyImplyLeading: false,
        actions: [
          // Dark mode toggle
          IconButton(
            tooltip: theme.isDark ? 'Switch to light' : 'Switch to dark',
            icon: Icon(theme.isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => theme.toggle(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search routines...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        tooltip: 'Add Routine',
        child: const Icon(Icons.add, size: 28),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: filtered.isEmpty
            ? const Center(child: Text('No routines yet. Tap the + button to add one.'))
            : Card(
                child: ReorderableListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: List.generate(filtered.length, (index) {
                    final r = filtered[index];
                    // Use Dismissible with confirmDismiss to distinguish directions:
                    return Dismissible(
                      key: ValueKey(r.id),
                      background: Container(
                        color: Colors.green.shade400,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 16),
                        child: const Icon(Icons.edit, color: Colors.white), // swipe right => edit
                      ),
                      secondaryBackground: Container(
                        color: Colors.red.shade400,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white), // swipe left => delete
                      ),
                      direction: DismissDirection.horizontal,
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          // swipe right (start->end) => open edit (do NOT dismiss)
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => EditRoutineScreen(id: r.id)),
                          );
                          return false; // prevent Dismissible from removing item
                        } else if (direction == DismissDirection.endToStart) {
                          // swipe left => confirm delete
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete'),
                              content: Text('Delete "${r.title}"?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                              ],
                            ),
                          );
                          return confirmed ?? false;
                        }
                        return false;
                      },
                      onDismissed: (direction) {
                        if (direction == DismissDirection.endToStart) {
                          // delete performed — capture for undo
                          final removed = provider.removeByIdWithIndex(r.id);
                          if (removed != null) {
                            final Routine removedRoutine = removed['routine'] as Routine;
                            final int removedIndex = removed['index'] as int;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('"${removedRoutine.title}" deleted'),
                                action: SnackBarAction(
                                  label: 'UNDO',
                                  onPressed: () {
                                    provider.insertAt(removedIndex, removedRoutine);
                                  },
                                ),
                              ),
                            );
                          }
                        }
                      },
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _priorityColor(r.priority),
                          child: Text(r.priority[0], style: const TextStyle(color: Colors.white)),
                        ),
                        title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${r.durationMinutes} min • ${r.time.hour.toString().padLeft(2, '0')}:${r.time.minute.toString().padLeft(2, '0')}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Move up',
                              icon: const Icon(Icons.arrow_upward),
                              onPressed: provider.routines.indexOf(r) > 0 ? () => provider.moveUp(provider.routines.indexOf(r)) : null,
                            ),
                            IconButton(
                              tooltip: 'Move down',
                              icon: const Icon(Icons.arrow_downward),
                              onPressed: provider.routines.indexOf(r) < provider.routines.length - 1
                                  ? () => provider.moveDown(provider.routines.indexOf(r))
                                  : null,
                            ),
                            // drag handle (system-generated when using ReorderableListView children)
                            ReorderableDragStartListener(
                              index: provider.routines.indexOf(r),
                              child: const Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Icon(Icons.drag_handle),
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.pushNamed(context, RoutineDetailScreen.routeName, arguments: {'id': r.id});
                        },
                      ),
                    );
                  }),
                  onReorder: (oldIndex, newIndex) {
                    // When filtered, indices correspond to filtered list; we translate to original indices.
                    // Easiest approach: reorder in provider using original indices by mapping ids.
                    final idList = filtered.map((e) => e.id).toList();
                    if (oldIndex < 0 || oldIndex >= idList.length) return;
                    // compute target id positions
                    // Map filtered index to original index
                    final String movingId = idList[oldIndex];
                    // find original index
                    final origOldIndex = provider.routines.indexWhere((r) => r.id == movingId);
                    // compute new filtered id at position newIndex (after move)
                    int adjNewIndex = newIndex;
                    if (oldIndex < newIndex) adjNewIndex = newIndex - 1;
                    // If newIndex equals length, place at end.
                    String? beforeId;
                    if (adjNewIndex >= 0 && adjNewIndex < idList.length) {
                      beforeId = idList[adjNewIndex];
                    } else {
                      beforeId = null;
                    }
                    // compute origNewIndex
                    int origNewIndex;
                    if (beforeId == null) {
                      origNewIndex = provider.routines.length;
                    } else {
                      origNewIndex = provider.routines.indexWhere((r) => r.id == beforeId);
                    }
                    provider.reorder(origOldIndex, origNewIndex);
                  },
                ),
              ),
      ),
    );
  }
}  // AI-ASSISTED : เรื่องการออกแบบโค้ด