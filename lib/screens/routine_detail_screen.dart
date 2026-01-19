import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/routine_provider.dart';
import '../models/routine.dart';

class RoutineDetailScreen extends StatelessWidget {
  static const routeName = '/detail';
  final String id;
  const RoutineDetailScreen({required this.id, super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RoutineProvider>(context);
    final routine = provider.routines.firstWhere((r) => r.id == id, orElse: () => throw Exception('Not found'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Routine Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              provider.removeById(routine.id);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(routine.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('Priority: ${routine.priority}'),
            const SizedBox(height: 8),
            Text('Duration: ${routine.durationMinutes} minutes'),
            const SizedBox(height: 8),
            Text('Time: ${routine.time.hour.toString().padLeft(2, '0')}:${routine.time.minute.toString().padLeft(2, '0')}'),
            const SizedBox(height: 16),
            const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(routine.description.isNotEmpty ? routine.description : '(no description)'),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                // For simplicity, we allow quick toggle of priority as an example edit action
                final newPriority = routine.priority == 'High' ? 'Medium' : 'High';
                provider.updateRoutine(routine.copyWith(priority: newPriority));
              },
              child: const Text('Toggle Priority (example edit)'),
            ),
          ],
        ),
      ),
    );
  }
}  // AI-ASSISTED : เรื่องการออกแบบโค้ด