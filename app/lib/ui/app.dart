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
    final system = ref.watch(systemColorProvider).value;
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: localeOf(look.language),
      // Material, Cupertino and Widgets texts in the app's languages.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(look.accent, Brightness.light, system: system),
      darkTheme: buildTheme(look.accent, Brightness.dark, system: system),
      themeMode: switch (look.theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
      home: const AppShell(),
    );
  }
}
