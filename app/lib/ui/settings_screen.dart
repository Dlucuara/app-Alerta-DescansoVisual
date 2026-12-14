import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../data/providers.dart';
import '../platform/break_alarms.dart';
import '../platform/providers.dart';
import '../sync/providers.dart';
import 'break_controller.dart';
import 'providers.dart';
import 'break_timer.dart';
import 'sync_settings.dart';
import 'theme.dart';

/// Break settings (RF-01, RF-02, RF-07). Changes are saved immediately.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// Slider values while dragging; saved on release.
  BreakSettings? _draft;

  void _save(BreakSettings s) {
    setState(() => _draft = null);
    ref.read(breakControllerProvider.notifier).updateSettings(s);
  }

  Future<void> _pickTime(BreakSettings s, {required bool start}) async {
    final current = start ? s.activeHours.start : s.activeHours.end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null) return;
    final time = DayTime(picked.hour, picked.minute);
    _save(
      s.copyWith(
        activeHours: start
            ? s.activeHours.copyWith(start: time)
            : s.activeHours.copyWith(end: time),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(breakControllerProvider).value?.settings;
    if (saved == null) return const Center(child: CircularProgressIndicator());
    final s = _draft ?? saved;
    final active = s.activeBreak;
    final hours = s.activeHours;
    final look = ref.watch(appearanceProvider).value ?? const Appearance();
    final shell = ref.watch(desktopShellProvider);
    final alarms = ref.watch(breakAlarmsProvider);
    final sync = ref.watch(syncServiceProvider);
    void saveLook(Appearance a) =>
        ref.read(breakRepositoryProvider).saveAppearance(a);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        SwitchListTile(
          title: Text(l10n.settingsActiveBreak),
          value: active.enabled,
          onChanged: (v) =>
              _save(s.copyWith(activeBreak: active.copyWith(enabled: v))),
        ),
        ListTile(
          enabled: active.enabled,
          title: Text(l10n.settingsEvery(active.interval.inMinutes)),
          subtitle: Slider(
            min: BreakSettings.minActiveInterval.inMinutes.toDouble(),
            max: BreakSettings.maxActiveInterval.inMinutes.toDouble(),
            divisions: 18,
            value: active.interval.inMinutes.toDouble(),
            onChanged: active.enabled
                ? (v) => setState(
                    () => _draft = s.copyWith(
                      activeBreak: active.copyWith(
                        interval: Duration(minutes: v.round()),
                      ),
                    ),
                  )
                : null,
            onChangeEnd: (_) => _save(_draft ?? s),
          ),
        ),
        ListTile(
          enabled: active.enabled,
          title: Text(l10n.settingsFor(active.duration.inMinutes)),
          subtitle: Slider(
            min: BreakSettings.minActiveDuration.inMinutes.toDouble(),
            max: BreakSettings.maxActiveDuration.inMinutes.toDouble(),
            divisions: 14,
            value: active.duration.inMinutes.toDouble(),
            onChanged: active.enabled
                ? (v) => setState(
                    () => _draft = s.copyWith(
                      activeBreak: active.copyWith(
                        duration: Duration(minutes: v.round()),
                      ),
                    ),
                  )
                : null,
            onChangeEnd: (_) => _save(_draft ?? s),
          ),
        ),
        const Divider(),
        SwitchListTile(
          title: Text(l10n.settingsMicroBreak),
          subtitle: Text(l10n.settingsMicroSubtitle),
          value: s.microBreak.enabled,
          onChanged: (v) =>
              _save(s.copyWith(microBreak: s.microBreak.copyWith(enabled: v))),
        ),
        const Divider(),
        SwitchListTile(
          title: Text(l10n.settingsLimitHours),
          subtitle: Text(l10n.settingsLimitHoursSubtitle),
          value: hours.enabled,
          onChanged: (v) =>
              _save(s.copyWith(activeHours: hours.copyWith(enabled: v))),
        ),
        ListTile(
          enabled: hours.enabled,
          title: Text(l10n.settingsStart),
          trailing: Text(hours.start.toString()),
          onTap: () => _pickTime(s, start: true),
        ),
        ListTile(
          enabled: hours.enabled,
          title: Text(l10n.settingsEnd),
          trailing: Text(hours.end.toString()),
          onTap: () => _pickTime(s, start: false),
        ),
        if (shell.detectsBusy || alarms.isSupported) ...[
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.do_not_disturb_on_outlined),
            title: Text(l10n.settingsWaitBusy),
            subtitle: Text(
              alarms.isSupported
                  ? l10n.settingsWaitBusyAndroid
                  : l10n.settingsWaitBusyWindows,
            ),
            value: ref.watch(waitWhileBusyProvider).value ?? true,
            onChanged: ref.read(breakRepositoryProvider).saveWaitWhileBusy,
          ),
        ],
        if (sync != null) ...[const Divider(), SyncTile(service: sync)],
        if (alarms.isSupported) ...[
          const Divider(),
          _OverlayTile(alarms: alarms),
          _ExactAlarmsTile(alarms: alarms),
        ],
        if (shell.supportsStartWithSystem) ...[
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.power_settings_new),
            title: Text(l10n.settingsStartWithWindows),
            subtitle: Text(l10n.settingsStartWithWindowsSubtitle),
            value: ref.watch(startWithSystemProvider).value ?? true,
            onChanged: (v) async {
              await ref.read(breakRepositoryProvider).saveStartWithSystem(v);
              await shell.setStartWithSystem(v);
            },
          ),
        ],
        const Divider(),
        SwitchListTile(
          secondary: const Icon(Icons.dark_mode_outlined),
          title: Text(l10n.settingsDarkMode),
          value: look.darkMode,
          onChanged: (v) => saveLook(look.copyWith(darkMode: v)),
        ),
        ListTile(
          leading: const Icon(Icons.palette_outlined),
          title: Text(l10n.settingsColor),
          subtitle: Text(accentName(l10n, look.accent)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final accent in AccentColor.values)
                _ColorSwatch(
                  accent: accent,
                  label: accentName(l10n, accent),
                  selected: accent == look.accent,
                  dark: look.darkMode,
                  onTap: () => saveLook(look.copyWith(accent: accent)),
                ),
            ],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: Text(l10n.settingsTimerStyle),
          subtitle: Text(timerStyleName(l10n, look.timerStyle)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final style in TimerStyle.values)
                _TimerStyleChoice(
                  style: style,
                  accent: look.accent,
                  label: timerStyleName(l10n, style),
                  selected: style == look.timerStyle,
                  onTap: () => saveLook(look.copyWith(timerStyle: style)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String timerStyleName(AppLocalizations l10n, TimerStyle style) =>
    switch (style) {
      TimerStyle.classic => l10n.timerStyleClassic,
      TimerStyle.retro => l10n.timerStyleRetro,
      TimerStyle.analog => l10n.timerStyleAnalog,
      TimerStyle.minimal => l10n.timerStyleMinimal,
    };

/// A small preview of a timer style, drawn like the (always dark) break
/// screen, with its name below and a border when selected.
class _TimerStyleChoice extends StatelessWidget {
  const _TimerStyleChoice({
    required this.style,
    required this.accent,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final TimerStyle style;
  final AccentColor accent;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outer = Theme.of(context);
    final dark = buildTheme(accent, Brightness.dark);
    final radius = BorderRadius.circular(16);
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          width: 128,
          child: Column(
            children: [
              Container(
                height: 104,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: dark.colorScheme.surfaceContainerLowest,
                  borderRadius: radius,
                  border: Border.all(
                    color: selected
                        ? outer.colorScheme.primary
                        : outer.colorScheme.outlineVariant,
                    width: selected ? 3 : 1,
                  ),
                ),
                child: Theme(
                  data: dark,
                  child: BreakTimer(
                    style: style,
                    remaining: const Duration(minutes: 5),
                    progress: 0.35,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: outer.textTheme.labelLarge?.copyWith(
                  color: selected ? outer.colorScheme.primary : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A round, selectable color sample. Shows the primary color the theme will
/// use, with a check mark when selected.
class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.accent,
    required this.label,
    required this.selected,
    required this.dark,
    required this.onTap,
  });

  final AccentColor accent;
  final String label;
  final bool selected;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = buildTheme(
      accent,
      dark ? Brightness.dark : Brightness.light,
    ).colorScheme;
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? Theme.of(context).colorScheme.onSurface
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: selected ? Icon(Icons.check, color: scheme.onPrimary) : null,
          ),
        ),
      ),
    );
  }
}

/// Whether break alarms fire on time (Android). When they may arrive late,
/// tapping opens the system screen to allow "Alarms & reminders".
class _ExactAlarmsTile extends ConsumerWidget {
  const _ExactAlarmsTile({required this.alarms});

  final BreakAlarms alarms;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exact = ref.watch(exactAlarmsProvider).value ?? true;
    return ListTile(
      leading: Icon(exact ? Icons.alarm_on : Icons.alarm_off),
      title: Text(l10n.settingsExactAlarms),
      subtitle: Text(
        exact ? l10n.settingsExactAlarmsOn : l10n.settingsExactAlarmsOff,
      ),
      trailing: exact ? null : const Icon(Icons.open_in_new),
      onTap: exact ? null : alarms.openExactAlarmSettings,
    );
  }
}

/// Whether breaks cover other apps (Android, FR-10). Without the
/// permission, tapping opens the system screen to allow "Display over other
/// apps".
class _OverlayTile extends ConsumerWidget {
  const _OverlayTile({required this.alarms});

  final BreakAlarms alarms;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final allowed = ref.watch(overlayAllowedProvider).value ?? true;
    return ListTile(
      leading: Icon(allowed ? Icons.block : Icons.notifications_outlined),
      title: Text(l10n.settingsBlockApps),
      subtitle: Text(
        allowed ? l10n.settingsBlockAppsOn : l10n.settingsBlockAppsOff,
      ),
      trailing: allowed ? null : const Icon(Icons.open_in_new),
      onTap: allowed ? null : alarms.openOverlaySettings,
    );
  }
}
