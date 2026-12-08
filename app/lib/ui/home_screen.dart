import 'package:material_ui/material_ui.dart';

/// Placeholder home screen until the scheduler and settings exist.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO(l10n): move strings to ES/EN localization files.
    return Scaffold(
      appBar: AppBar(title: const Text('Descanso Visual')),
      body: const Center(child: Text('Descanso Visual')),
    );
  }
}
