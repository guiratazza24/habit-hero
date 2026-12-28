import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_style.dart';
import '../widgets/habits_body.dart';
import 'habit_form_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  void _openForm(BuildContext context, [Habit? habit]) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => HabitFormScreen(habit: habit)),
  );

  void _delete(BuildContext context, Habit habit) {
    final provider = context.read<HabitProvider>();
    final index = provider.remove(habit);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${habit.name}" deleted'),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => provider.restore(index, habit),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ready = context.select<HabitProvider, bool>(
      (p) => !p.loading && !p.failed,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      floatingActionButton: ready
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('New habit'),
            )
          : null,
      body: HabitsBody(
        builder: (context, provider) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            _DayProgress(provider),
            const SizedBox(height: 16),
            for (final habit in provider.habits)
              _HabitTile(
                key: ValueKey(habit.id),
                habit: habit,
                today: provider.today,
                onToggle: () => provider.toggleToday(habit.id),
                onEdit: () => _openForm(context, habit),
                onDelete: () => _delete(context, habit),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayProgress extends StatelessWidget {
  const _DayProgress(this.provider);

  final HabitProvider provider;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = provider.habits.length;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: provider.allDone
            ? scheme.primaryContainer
            : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${provider.doneToday} / $total done',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                switchInCurve: Curves.elasticOut,
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  provider.allDone ? Icons.emoji_events : Icons.flag_outlined,
                  key: ValueKey(provider.allDone),
                  size: 36,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(end: provider.doneToday / total),
            duration: const Duration(milliseconds: 400),
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 10,
              borderRadius: BorderRadius.circular(5),
              semanticsLabel: 'Habits done today',
            ),
          ),
          if (provider.allDone) const Text('All done for today. Well played!'),
        ],
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    super.key,
    required this.habit,
    required this.today,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle, onEdit, onDelete;

  @override
  Widget build(BuildContext context) {
    final streak = habit.streak(today);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onToggle,
        leading: HabitAvatar(habit),
        title: Text(habit.name),
        subtitle: Text(streak == 0 ? 'No streak yet' : '$streak-day streak'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: habit.isDoneOn(today),
              onChanged: (_) => onToggle(),
              semanticLabel: '${habit.name} done today',
            ),
            PopupMenuButton<VoidCallback>(
              tooltip: 'Options for ${habit.name}',
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(value: onEdit, child: const Text('Edit')),
                PopupMenuItem(value: onDelete, child: const Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
