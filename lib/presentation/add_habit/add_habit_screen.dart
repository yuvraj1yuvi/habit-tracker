import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/habit.dart';
import '../../providers/habit_provider.dart';
import '../../core/constants/app_icons.dart';

class AddHabitScreen extends ConsumerStatefulWidget {
  final Habit? habit;
  const AddHabitScreen({super.key, this.habit});

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;
  
  late int _selectedColor; 
  late int _selectedIcon; 
  
  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.habit?.title);
    _descController = TextEditingController(text: widget.habit?.description);
    _selectedColor = widget.habit?.color ?? 0xFF6200EE;
    _selectedIcon = widget.habit?.iconCode ?? 0xe84f;
  }
  
  final List<int> _colors = [
    0xFF6200EE, // Purple
    0xFF03DAC6, // Teal
    0xFFB00020, // Red
    0xFFFF9800, // Orange
    0xFF2196F3, // Blue
    0xFF4CAF50, // Green
  ];

  final List<int> _icons = AppIcons.supportedIcons.keys.toList();

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _saveHabit() {
    if (_formKey.currentState!.validate()) {
      final habit = widget.habit ?? Habit();
      
      habit
        ..title = _titleController.text
        ..description = _descController.text.isNotEmpty ? _descController.text : null
        ..frequency = HabitFrequency.daily
        ..createdAt = widget.habit?.createdAt ?? DateTime.now()
        ..color = _selectedColor
        ..iconCode = _selectedIcon;
      
      ref.read(habitRepositoryProvider).saveHabit(habit);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.habit == null ? 'New Habit' : 'Edit Habit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Habit Name',
                  hintText: 'e.g. Drink Water',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Please enter a name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'e.g. 8 glasses a day',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              Text('Color', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _colors.length,
                  separatorBuilder: (c, i) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final color = _colors[index];
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: CircleAvatar(
                        backgroundColor: Color(color),
                        child: _selectedColor == color ? const Icon(Icons.check, color: Colors.white) : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Text('Icon', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: _icons.map((code) => GestureDetector(
                  onTap: () => setState(() => _selectedIcon = code),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _selectedIcon == code ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _selectedIcon == code ? Theme.of(context).primaryColor : Colors.grey.shade300),
                    ),
                    child: Icon(AppIcons.getIcon(code), size: 28, color: _selectedIcon == code ? Theme.of(context).primaryColor : null),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _saveHabit,
                  child: const Text('Create Habit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
