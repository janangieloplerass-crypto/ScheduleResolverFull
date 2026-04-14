import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';

class TaskInputScreen extends StatefulWidget {
  const TaskInputScreen({super.key});

  @override
  State<TaskInputScreen> createState() => _TaskInputScreenState();
}

class _TaskInputScreenState extends State<TaskInputScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form Fields
  String _title = '';
  String _category = 'Study';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);
  int _urgency = 3;
  int _importance = 3;
  double _effort = 1.0;
  String _energyLevel = 'Medium';

  final List<String> _categories = ['Study', 'Work', 'Personal', 'Health', 'Social'];
  final List<String> _energyLevels = ['High', 'Medium', 'Low'];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      Provider.of<ScheduleProvider>(context, listen: false).addTask(
        title: _title,
        category: _category,
        date: _selectedDate,
        startTime: _startTime,
        endTime: _endTime,
        urgency: _urgency,
        importance: _importance,
        estimatedEffortHours: _effort,
        energyLevel: _energyLevel,
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Task')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Task Title', border: OutlineInputBorder()),
                validator: (val) => val == null || val.isEmpty ? 'Enter a title' : null,
                onSaved: (val) => _title = val!,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _category = val as String),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text('Date'),
                      subtitle: Text("\${_selectedDate.toLocal()}".split(' ')[0]),
                      onTap: _pickDate,
                      tileColor: Colors.grey.shade100,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text('Start'),
                      subtitle: Text(_startTime.format(context)),
                      onTap: () => _pickTime(true),
                      tileColor: Colors.grey.shade100,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ListTile(
                      title: const Text('End'),
                      subtitle: Text(_endTime.format(context)),
                      onTap: () => _pickTime(false),
                      tileColor: Colors.grey.shade100,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Text('Urgency (1-5): \$_urgency'),
              Slider(
                value: _urgency.toDouble(),
                min: 1, max: 5, divisions: 4,
                onChanged: (val) => setState(() => _urgency = val.toInt()),
              ),

              Text('Importance (1-5): \$_importance'),
              Slider(
                value: _importance.toDouble(),
                min: 1, max: 5, divisions: 4,
                onChanged: (val) => setState(() => _importance = val.toInt()),
              ),

              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Effort (Hours)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                initialValue: '1.0',
                onSaved: (val) => _effort = double.parse(val ?? '1.0'),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField(
                value: _energyLevel,
                decoration: const InputDecoration(labelText: 'Energy Required', border: OutlineInputBorder()),
                items: _energyLevels.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => _energyLevel = val as String),
              ),

              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveTask,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                  child: const Text('Save Task', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}