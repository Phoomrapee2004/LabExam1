import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/routine.dart';
import '../providers/routine_provider.dart';
import '../widgets/animated_button.dart';

class AddRoutineScreen extends StatefulWidget {
  const AddRoutineScreen({super.key});

  @override
  State<AddRoutineScreen> createState() => _AddRoutineScreenState();
}

class _AddRoutineScreenState extends State<AddRoutineScreen> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  String _priority = 'Medium';
  int _duration = 30;
  TimeOfDay? _time = TimeOfDay.now();

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time ?? TimeOfDay.now());
    if (picked != null) setState(() => _time = picked);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState?.save();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final routine = Routine(
      id: id,
      title: _title,
      description: _description,
      durationMinutes: _duration,
      priority: _priority,
      time: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, _time?.hour ?? 0, _time?.minute ?? 0),
    );
    Provider.of<RoutineProvider>(context, listen: false).addRoutine(routine);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Routine')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                onSaved: (v) => _title = v?.trim() ?? '',
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter a title';
                  if (v.trim().length < 3) return 'Title must be at least 3 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (v) => _description = v?.trim() ?? '',
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                keyboardType: TextInputType.number,
                initialValue: '30',
                onSaved: (v) => _duration = int.tryParse(v ?? '') ?? 30,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null) return 'Enter a valid number';
                  if (n <= 0) return 'Duration must be > 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _priority,
                items: const [
                  DropdownMenuItem(value: 'Low', child: Text('Low')),
                  DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'High', child: Text('High')),
                ],
                onChanged: (v) => setState(() => _priority = v ?? 'Medium'),
                decoration: const InputDecoration(labelText: 'Priority'),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Time'),
                subtitle: Text(_time == null ? 'Not set' : _time!.format(context)),
                trailing: ElevatedButton(onPressed: _pickTime, child: const Text('Pick')),
              ),
              const SizedBox(height: 24),
              Center(
                child: AnimatedScaleButton(
                  onPressed: _submit,
                  child: Container(
                    decoration: BoxDecoration(color: Theme.of(context).primaryColor, borderRadius: BorderRadius.circular(8)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: const Text('Add Routine', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}  // AI-ASSISTED : เรื่องการออกแบบโค้ด