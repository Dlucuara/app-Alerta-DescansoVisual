import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'app_shell.dart';

/// Root widget of the app.
class DescansoVisualApp extends StatelessWidget {
  const DescansoVisualApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      // Material, Cupertino and Widgets localizations for ES/EN.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const AppShell(),
    );
  }
}
