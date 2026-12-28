import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_style.dart';

/// Adds a habit, or edits [habit] when it is given.
class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.habit?.name);
  late String _icon = widget.habit?.icon ?? habitIcons.keys.first;
  late int _color = widget.habit?.color ?? habitColors.values.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<HabitProvider>();
    final name = _name.text.trim();
    final habit = widget.habit;
    if (habit == null) {
      provider.add(name, _icon, _color);
    } else {
      provider.edit(habit.id, name, _icon, _color);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit == null ? 'New habit' : 'Edit habit'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              autofocus: widget.habit == null,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Drink water',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Give your habit a name'
                  : null,
              onFieldSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Text('Icon', style: titleStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in habitIcons.entries)
                  ChoiceChip(
                    avatar: Icon(value),
                    label: Text(key),
                    showCheckmark: false,
                    selected: _icon == key,
                    onSelected: (_) => setState(() => _icon = key),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Colour', style: titleStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final MapEntry(:key, :value) in habitColors.entries)
                  ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: Color(value)),
                    label: Text(key),
                    showCheckmark: false,
                    selected: _color == value,
                    onSelected: (_) => setState(() => _color = value),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
