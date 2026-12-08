import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import 'app_shell.dart';
import 'providers.dart';
import 'theme.dart';

/// Root widget of the app.
class DescansoVisualApp extends ConsumerWidget {
  const DescansoVisualApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = ref.watch(appearanceProvider).value ?? const Appearance();
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      // Material, Cupertino and Widgets localizations for ES/EN.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(look.accent, Brightness.light),
      darkTheme: buildTheme(look.accent, Brightness.dark),
      themeMode: look.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: const AppShell(),
    );
  }
}
