import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/routine.dart';
import '../providers/routine_provider.dart';
import '../widgets/animated_button.dart';

class EditRoutineScreen extends StatefulWidget {
  static const routeName = '/edit';
  final String id;
  const EditRoutineScreen({required this.id, super.key});

  @override
  State<EditRoutineScreen> createState() => _EditRoutineScreenState();
}

class _EditRoutineScreenState extends State<EditRoutineScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  late String _description;
  late int _duration;
  late String _priority;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<RoutineProvider>(context, listen: false);
    final r = provider.routines.firstWhere((e) => e.id == widget.id);
    _title = r.title;
    _description = r.description;
    _duration = r.durationMinutes;
    _priority = r.priority;
    _time = TimeOfDay(hour: r.time.hour, minute: r.time.minute);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time ?? TimeOfDay.now());
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState?.save();
    final updated = Routine(
      id: widget.id,
      title: _title,
      description: _description,
      durationMinutes: _duration,
      priority: _priority,
      time: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, _time?.hour ?? 0, _time?.minute ?? 0),
    );
    Provider.of<RoutineProvider>(context, listen: false).updateRoutine(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Routine'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                onSaved: (v) => _title = v?.trim() ?? '',
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter a title';
                  if (v.trim().length < 3) return 'At least 3 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _description,
                decoration: const InputDecoration(labelText: 'Description'),
                onSaved: (v) => _description = v?.trim() ?? '',
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _duration.toString(),
                decoration: const InputDecoration(labelText: 'Duration (minutes)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => _duration = int.tryParse(v ?? '') ?? 30,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  if (n == null || n <= 0) return 'Enter a positive number';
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
                subtitle: Text(_time?.format(context) ?? 'Not set'),
                trailing: ElevatedButton(
                  onPressed: _pickTime,
                  child: const Text('Pick'),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: AnimatedScaleButton(
                  onPressed: _submit,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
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