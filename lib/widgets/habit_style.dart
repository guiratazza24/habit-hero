import 'package:material_ui/material_ui.dart';

import '../models/habit.dart';

const habitIcons = <String, IconData>{
  'Water': Icons.water_drop,
  'Reading': Icons.menu_book,
  'Walk': Icons.directions_walk,
  'Sport': Icons.fitness_center,
  'Sleep': Icons.bedtime,
  'Food': Icons.restaurant,
  'Study': Icons.school,
  'Calm': Icons.self_improvement,
  'Music': Icons.music_note,
  'Cleaning': Icons.cleaning_services,
};

const habitColors = <String, int>{
  'Teal': 0xFF00796B,
  'Blue': 0xFF1565C0,
  'Purple': 0xFF6A1B9A,
  'Pink': 0xFFC2185B,
  'Red': 0xFFC62828,
  'Brown': 0xFF6D4C41,
};

class HabitAvatar extends StatelessWidget {
  const HabitAvatar(this.habit, {super.key});

  final Habit habit;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    backgroundColor: Color(habit.color),
    foregroundColor: Colors.white,
    child: Icon(habitIcons[habit.icon] ?? Icons.star),
  );
}
