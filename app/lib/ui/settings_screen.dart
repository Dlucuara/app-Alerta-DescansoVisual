import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/core.dart';
import '../l10n/app_localizations.dart';
import '../data/providers.dart';
import '../platform/break_alarms.dart';
import '../platform/links.dart';
import '../platform/providers.dart';
import '../sync/providers.dart';
import 'break_controller.dart';
import 'providers.dart';
import 'break_timer.dart';
import 'sync_settings.dart';
import 'theme.dart';

/// Settings by category (RF-01, RF-02, RF-07): each row shows what is set
/// and opens its own page. Changes are saved immediately.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(breakControllerProvider).value?.settings;
    if (s == null) return const Center(child: CircularProgressIndicator());
    final look = ref.watch(appearanceProvider).value ?? const Appearance();
    final sync = ref.watch(syncServiceProvider);
    final active = s.activeBreak;
    final hours = s.activeHours;

    final breaks = active.enabled
        ? l10n.settingsBreaksSummary(
            active.interval.inMinutes,
            active.duration.inMinutes,
          )
        : l10n.settingsBreaksOff;
    final appearance = [
      themeChoiceName(l10n, look.theme),
      accentName(l10n, look.accent),
      timerStyleName(l10n, look.timerStyle),
    ].join(' · ');

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _CategoryTile(
          icon: Icons.timer_outlined,
          title: l10n.settingsBreaks,
          subtitle: s.microBreak.enabled ? '$breaks · 20-20-20' : breaks,
          page: const _BreaksPage(),
        ),
        _CategoryTile(
          icon: Icons.schedule,
          title: l10n.settingsSchedule,
          subtitle: hours.enabled
              ? l10n.settingsHoursRange(
                  hours.start.toString(),
                  hours.end.toString(),
                )
              : l10n.settingsAllDay,
          page: const _SchedulePage(),
        ),
        if (_DevicePage.hasContent(ref))
          _CategoryTile(
            icon: Icons.devices_other_outlined,
            title: l10n.settingsDevice,
            subtitle: l10n.settingsDeviceSubtitle,
            page: const _DevicePage(),
          ),
        if (sync != null) SyncTile(service: sync),
        _CategoryTile(
          icon: Icons.palette_outlined,
          title: l10n.settingsAppearance,
          subtitle: appearance,
          page: const _AppearancePage(),
        ),
        _CategoryTile(
          icon: Icons.language,
          title: l10n.settingsLanguage,
          subtitle: languageName(l10n, look.language),
          page: const _LanguagePage(),
        ),
        const _PrivacyTile(),
      ],
    );
  }
}

/// Opens the privacy policy in the browser (FR-22).
class _PrivacyTile extends ConsumerWidget {
  const _PrivacyTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    leading: const Icon(Icons.privacy_tip_outlined),
    title: Text(AppLocalizations.of(context).settingsPrivacy),
    trailing: const Icon(Icons.open_in_new),
    onTap: () async {
      final messenger = ScaffoldMessenger.of(context);
      final page = privacyPolicyPage(
        Localizations.localeOf(context).languageCode,
      );
      if (await ref.read(openLinkProvider)(page)) return;
      // No browser: at least show the address.
      messenger.showSnackBar(SnackBar(content: Text('$page')));
    },
  );
}

/// Opens Settings as its own page, above Home or History.
void openSettings(BuildContext context) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).navSettings)),
      body: const SettingsScreen(),
    ),
  ),
);

/// The gear that opens Settings.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, this.color, this.background});

  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).navSettings,
    color: color,
    style: background == null
        ? null
        : IconButton.styleFrom(backgroundColor: background),
    icon: const Icon(Icons.settings_outlined),
    onPressed: () => openSettings(context),
  );
}

String themeChoiceName(AppLocalizations l10n, ThemeChoice t) => switch (t) {
  ThemeChoice.system => l10n.themeSystem,
  ThemeChoice.light => l10n.themeLight,
  ThemeChoice.dark => l10n.themeDark,
};

/// A row of the Settings list that opens a category page.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(subtitle),
    trailing: const Icon(Icons.chevron_right),
    onTap: () =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page)),
  );
}

/// A category page: its name in the app bar, its settings below.
class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: children,
    ),
  );
}

void _saveSettings(WidgetRef ref, BreakSettings s) =>
    ref.read(breakControllerProvider.notifier).updateSettings(s);

/// Active break interval and length, and the optional 20-20-20 break.
class _BreaksPage extends ConsumerStatefulWidget {
  const _BreaksPage();

  @override
  ConsumerState<_BreaksPage> createState() => _BreaksPageState();
}

class _BreaksPageState extends ConsumerState<_BreaksPage> {
  /// Slider values while dragging; saved on release.
  BreakSettings? _draft;

  void _save(BreakSettings s) {
    setState(() => _draft = null);
    _saveSettings(ref, s);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(breakControllerProvider).value?.settings;
    if (saved == null) return const SizedBox.shrink();
    final s = _draft ?? saved;
    final active = s.activeBreak;

    return _Page(
      title: l10n.settingsBreaks,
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
        SwitchListTile(
          title: Text(l10n.settingsGuidedBlink),
          subtitle: Text(l10n.settingsGuidedBlinkSubtitle),
          value: s.guidedBlink,
          onChanged: active.enabled
              ? (v) => _save(s.copyWith(guidedBlink: v))
              : null,
        ),
        SwitchListTile(
          title: Text(l10n.settingsBlinkCues),
          subtitle: Text(l10n.settingsBlinkCuesSubtitle),
          value: s.blinkCues,
          onChanged: active.enabled && s.guidedBlink
              ? (v) => _save(s.copyWith(blinkCues: v))
              : null,
        ),
        const Divider(),
        SwitchListTile(
          title: Text(l10n.settingsMicroBreak),
          subtitle: Text(l10n.settingsMicroSubtitle),
          value: s.microBreak.enabled,
          onChanged: (v) =>
              _save(s.copyWith(microBreak: s.microBreak.copyWith(enabled: v))),
        ),
      ],
    );
  }
}

/// Optional limit of breaks to a time window (RF-07).
class _SchedulePage extends ConsumerWidget {
  const _SchedulePage();

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    BreakSettings s, {
    required bool start,
  }) async {
    final current = start ? s.activeHours.start : s.activeHours.end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null) return;
    final time = DayTime(picked.hour, picked.minute);
    _saveSettings(
      ref,
      s.copyWith(
        activeHours: start
            ? s.activeHours.copyWith(start: time)
            : s.activeHours.copyWith(end: time),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(breakControllerProvider).value?.settings;
    if (s == null) return const SizedBox.shrink();
    final hours = s.activeHours;
    return _Page(
      title: l10n.settingsSchedule,
      children: [
        SwitchListTile(
          title: Text(l10n.settingsLimitHours),
          subtitle: Text(l10n.settingsLimitHoursSubtitle),
          value: hours.enabled,
          onChanged: (v) => _saveSettings(
            ref,
            s.copyWith(activeHours: hours.copyWith(enabled: v)),
          ),
        ),
        ListTile(
          enabled: hours.enabled,
          title: Text(l10n.settingsStart),
          trailing: Text(hours.start.toString()),
          onTap: () => _pickTime(context, ref, s, start: true),
        ),
        ListTile(
          enabled: hours.enabled,
          title: Text(l10n.settingsEnd),
          trailing: Text(hours.end.toString()),
          onTap: () => _pickTime(context, ref, s, start: false),
        ),
      ],
    );
  }
}

/// What only applies to this device: waiting while busy, blocking apps and
/// on-time alarms (Android), full-screen breaks and starting with Windows.
class _DevicePage extends ConsumerWidget {
  const _DevicePage();

  static bool hasContent(WidgetRef ref) {
    final shell = ref.watch(desktopShellProvider);
    final alarms = ref.watch(breakAlarmsProvider);
    return shell.detectsBusy ||
        shell.supportsFullScreenBreak ||
        alarms.isSupported ||
        shell.supportsStartWithSystem;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shell = ref.watch(desktopShellProvider);
    final alarms = ref.watch(breakAlarmsProvider);
    return _Page(
      title: l10n.settingsDevice,
      children: [
        if (shell.detectsBusy || alarms.isSupported)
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
        if (shell.supportsFullScreenBreak)
          SwitchListTile(
            secondary: const Icon(Icons.fullscreen),
            title: Text(l10n.settingsFullScreen),
            subtitle: Text(l10n.settingsFullScreenSubtitle),
            value: ref.watch(fullScreenBreakProvider).value ?? true,
            onChanged: ref.read(breakRepositoryProvider).saveFullScreenBreak,
          ),
        if (alarms.isSupported) ...[
          _OverlayTile(alarms: alarms),
          _ExactAlarmsTile(alarms: alarms),
        ],
        if (shell.supportsStartWithSystem)
          SwitchListTile(
            secondary: const Icon(Icons.power_settings_new),
            title: Text(l10n.settingsStartWithWindows),
            subtitle: Text(l10n.settingsStartWithWindowsSubtitle),
            value: ref.watch(startWithSystemProvider).value ?? true,
            onChanged: (v) async {
              await ref.read(breakRepositoryProvider).saveStartWithSystem(v);
              final open = ref.read(openLinkProvider);
              if (await shell.setStartWithSystem(v) || !v) return;
              // Turned off in Windows itself: only the user can undo that.
              await open(Uri.parse('ms-settings:startupapps'));
            },
          ),
      ],
    );
  }
}

/// Light or dark, the color and the break timer's style.
class _AppearancePage extends ConsumerWidget {
  const _AppearancePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final look = ref.watch(appearanceProvider).value ?? const Appearance();
    final system = ref.watch(systemColorProvider).value;
    void saveLook(Appearance a) =>
        ref.read(breakRepositoryProvider).saveAppearance(a);
    // The device color shows only where the device offers one.
    final accents = [
      for (final a in AccentColor.values)
        if (a != AccentColor.system || system != null) a,
    ];
    const pad = EdgeInsets.symmetric(horizontal: 16);

    return _Page(
      title: l10n.settingsAppearance,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(l10n.settingsTheme, style: text.titleSmall),
        ),
        Padding(
          padding: pad,
          child: SegmentedButton<ThemeChoice>(
            showSelectedIcon: false,
            segments: [
              for (final (t, icon) in [
                (ThemeChoice.system, Icons.brightness_auto_outlined),
                (ThemeChoice.light, Icons.light_mode_outlined),
                (ThemeChoice.dark, Icons.dark_mode_outlined),
              ])
                ButtonSegment(
                  value: t,
                  icon: Icon(icon),
                  label: Text(themeChoiceName(l10n, t)),
                ),
            ],
            selected: {look.theme},
            onSelectionChanged: (v) => saveLook(look.copyWith(theme: v.first)),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: pad,
          child: Text(
            '${l10n.settingsColor} · ${accentName(l10n, look.accent)}',
            style: text.titleSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final accent in accents)
                _ColorSwatch(
                  accent: accent,
                  system: system,
                  label: accentName(l10n, accent),
                  selected: accent == look.accent,
                  onTap: () => saveLook(look.copyWith(accent: accent)),
                ),
            ],
          ),
        ),
        Padding(
          padding: pad,
          child: Text(
            '${l10n.settingsTimerStyle} · '
            '${timerStyleName(l10n, look.timerStyle)}',
            style: text.titleSmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final style in TimerStyle.values)
                _TimerStyleChoice(
                  style: style,
                  accent: look.accent,
                  system: system,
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

/// The app's language on this device.
class _LanguagePage extends ConsumerWidget {
  const _LanguagePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final look = ref.watch(appearanceProvider).value ?? const Appearance();
    return _Page(
      title: l10n.settingsLanguage,
      children: [
        RadioGroup<AppLanguage>(
          groupValue: look.language,
          onChanged: (v) => ref
              .read(breakRepositoryProvider)
              .saveAppearance(look.copyWith(language: v)),
          child: Column(
            children: [
              for (final language in AppLanguage.values)
                RadioListTile(
                  value: language,
                  title: Text(languageName(l10n, language)),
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
    required this.system,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final TimerStyle style;
  final AccentColor accent;
  final Color? system;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outer = Theme.of(context);
    final dark = buildTheme(accent, Brightness.dark, system: system);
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
    required this.system,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AccentColor accent;
  final Color? system;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outer = Theme.of(context);
    final scheme = buildTheme(
      accent,
      outer.brightness,
      system: system,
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
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? outer.colorScheme.onSurface
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: selected
                ? Icon(Icons.check, color: scheme.onPrimary)
                // The device color is marked, so it reads as "follows the
                // device" and not as one more fixed color.
                : accent == AccentColor.system
                ? Icon(Icons.wallpaper, color: scheme.onPrimary, size: 20)
                : null,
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
