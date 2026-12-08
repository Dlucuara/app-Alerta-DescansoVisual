import 'package:material_ui/material_ui.dart';

import 'home_screen.dart';

/// Root widget of the app.
class DescansoVisualApp extends StatelessWidget {
  const DescansoVisualApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Descanso Visual',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const HomeScreen(),
    );
  }
}
