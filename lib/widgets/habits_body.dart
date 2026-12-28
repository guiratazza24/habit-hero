import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/habit_provider.dart';

/// Shows the loading, error and empty states, or [builder] once there are habits.
class HabitsBody extends StatelessWidget {
  const HabitsBody({super.key, required this.builder});

  final Widget Function(BuildContext, HabitProvider) builder;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HabitProvider>();
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.failed) {
      return _Message(
        icon: Icons.error_outline,
        text: 'Your habits could not be loaded.',
        action: FilledButton(
          onPressed: provider.load,
          child: const Text('Retry'),
        ),
      );
    }
    if (provider.habits.isEmpty) {
      return const _Message(
        icon: Icons.emoji_events_outlined,
        text: 'No habits yet.\nAdd your first one from the Today tab.',
      );
    }
    return builder(context, provider);
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          ?action,
        ],
      ),
    ),
  );
}
