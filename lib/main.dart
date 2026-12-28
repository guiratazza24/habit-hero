import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/habit_provider.dart';
import 'screens/home_shell.dart';
import 'services/habit_storage.dart';

void main() => runApp(
  ChangeNotifierProvider(
    create: (_) => HabitProvider(HabitStorage())..load(),
    child: const HabitHeroApp(),
  ),
);

class HabitHeroApp extends StatelessWidget {
  const HabitHeroApp({super.key});

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.teal,
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'HabitHero',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: const HomeShell(),
  );
}
