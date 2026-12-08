import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'break_controller.dart';
import 'break_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'providers.dart';
import 'settings_screen.dart';

/// Bottom navigation (Home, History, Settings). While the app runs, it also
/// opens the break screen when the next break is due.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _tab = 0;
  bool _breakOpen = false;

  Future<void> _maybeStartBreak(DateTime now) async {
    if (_breakOpen) return;
    final due = ref.read(breakControllerProvider).value?.nextBreak;
    if (due == null || now.isBefore(due.at)) return;
    _breakOpen = true;
    // The device may have slept: restart stale counts before showing it.
    final session = await ref.read(breakControllerProvider.notifier).refresh();
    final next = session.nextBreak;
    if (mounted && next != null && !ref.read(nowProvider)().isBefore(next.at)) {
      await showBreakScreen(context, kind: next.kind, duration: next.duration);
    }
    _breakOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(tickerProvider, (_, next) {
      final now = next.value;
      if (now != null) _maybeStartBreak(now);
    });

    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: switch (_tab) {
        0 => const HomeScreen(),
        1 => const HistoryScreen(),
        _ => const SettingsScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.timer_outlined),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: l10n.navHistory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
