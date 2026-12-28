import 'package:material_ui/material_ui.dart';

import '../models/habit.dart';
import '../widgets/habit_style.dart';
import '../widgets/habits_body.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Statistics')),
    body: HabitsBody(
      builder: (context, provider) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final habit in provider.habits)
            _HabitStats(habit: habit, today: provider.today),
        ],
      ),
    ),
  );
}

class _HabitStats extends StatelessWidget {
  const _HabitStats({required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: 16,
        children: [
          Row(
            spacing: 12,
            children: [
              HabitAvatar(habit),
              Expanded(
                child: Text(
                  habit.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          Row(
            children: [
              _Figure('Current streak', habit.streak(today)),
              _Figure('Total days', habit.doneDays.length),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 6; i >= 0; i--)
                _DayDot(habit: habit, day: daysBefore(today, i)),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.value);

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text('$value', style: Theme.of(context).textTheme.headlineMedium),
        Text(label, textAlign: TextAlign.center),
      ],
    ),
  );
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.habit, required this.day});

  final Habit habit;
  final DateTime day;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final done = habit.isDoneOn(day);
    return Semantics(
      label: '${dayKey(day)}, ${done ? 'done' : 'not done'}',
      excludeSemantics: true,
      child: Column(
        spacing: 4,
        children: [
          Text(_letters[day.weekday - 1]),
          CircleAvatar(
            radius: 16,
            backgroundColor: done
                ? Color(habit.color)
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: done
                ? Colors.white
                : Theme.of(context).colorScheme.onSurfaceVariant,
            child: done
                ? const Icon(Icons.check, size: 18)
                : Text('${day.day}', style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
