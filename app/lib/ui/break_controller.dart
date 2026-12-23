import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/core.dart';
import '../data/break_repository.dart';
import '../data/providers.dart';
import 'providers.dart';

/// Settings, scheduler state and the next break, as seen by the UI.
final class BreakSession {
  const BreakSession({
    required this.settings,
    required this.schedulerState,
    required this.nextBreak,
  });

  final BreakSettings settings;
  final SchedulerState schedulerState;

  /// `null` when no break will fire (paused indefinitely or all disabled).
  final ScheduledBreak? nextBreak;

  bool get canSnooze => BreakScheduler(settings).canSnooze(schedulerState);
}

final breakControllerProvider =
    AsyncNotifierProvider<BreakController, BreakSession>(BreakController.new);

/// Applies user actions to the scheduler and persists the result.
class BreakController extends AsyncNotifier<BreakSession> {
  BreakRepository get _repo => ref.read(breakRepositoryProvider);
  DateTime _now() => ref.read(nowProvider)();

  @override
  Future<BreakSession> build() async {
    final settings = await _repo.loadSettings();
    final loaded = await _repo.loadSchedulerState();
    final schedulerState = BreakScheduler(settings).catchUp(loaded, _now());
    if (schedulerState != loaded) {
      await _repo.saveSchedulerState(schedulerState);
    }
    return _session(settings, schedulerState);
  }

  /// Restarts stale counts (for example after the device slept overnight) and
  /// returns the up-to-date session. Call before showing a due break.
  Future<BreakSession> refresh() async {
    await _updateState((s, st, now) => BreakScheduler(s).catchUp(st, now));
    return future;
  }

  /// Shows what is stored now, without changing it: after sync stored
  /// settings or state that came from another device.
  Future<void> reload() async {
    final settings = await _repo.loadSettings();
    final st = await _repo.loadSchedulerState();
    state = AsyncData(_session(settings, st));
  }

  /// Records how a break ended and schedules the next one. [at] is when it
  /// ended, if not now (a break that ended outside the app).
  Future<void> recordOutcome(
    BreakKind kind,
    BreakOutcome outcome, {
    DateTime? at,
  }) async {
    final current = await future;
    final now = at ?? _now();
    final next = BreakScheduler(current.settings)
        .recordOutcome(current.schedulerState, kind, outcome, now);
    await _repo.saveSchedulerState(next);
    await _repo.addEvent(BreakEvent(kind: kind, outcome: outcome, at: now));
    state = AsyncData(_session(current.settings, next));
  }

  /// The user was away from the computer for [away], until now. If that
  /// counts as a break, records it (outcome [BreakOutcome.away]) so the
  /// count starts over, and returns its kind. With [phoneLinked] only a
  /// break that came due meanwhile counts ([BreakScheduler.restFrom]).
  Future<BreakKind?> recordAway(
    Duration away, {
    bool phoneLinked = false,
  }) async {
    final current = await future;
    final kind = BreakScheduler(
      current.settings,
    ).restFrom(current.schedulerState, away, _now(), phoneLinked: phoneLinked);
    if (kind == null) return null;
    await recordOutcome(kind, BreakOutcome.away);
    return kind;
  }

  /// Marks a break as started now, so the user's other devices show it too.
  Future<void> beginBreak(BreakKind kind, Duration duration) => _updateState(
    (s, st, now) => BreakScheduler(s).beginBreak(st, kind, duration, now),
  );

  /// Starts the countdown from zero.
  Future<void> start() =>
      _updateState((s, st, now) => BreakScheduler(s).start(now));

  /// Stops the countdown until [start].
  Future<void> stop({bool byInactivity = false}) => _updateState(
    (s, st, now) => BreakScheduler(s).stop(byInactivity: byInactivity),
  );

  /// Pauses reminders for [duration], or until [resume] when `null`.
  Future<void> pause({Duration? duration}) => _updateState(
    (s, st, now) => BreakScheduler(s).pause(st, now, duration: duration),
  );

  Future<void> resume() =>
      _updateState((s, st, now) => BreakScheduler(s).resume(st, now));

  /// Saves [settings]. A break that is turned on starts counting from now.
  Future<void> updateSettings(BreakSettings settings) async {
    final current = await future;
    final scheduler = BreakScheduler(settings);
    final now = _now();
    var st = current.schedulerState;
    if (settings.activeBreak.enabled && !current.settings.activeBreak.enabled) {
      st = scheduler.restartCount(st, BreakKind.active, now);
    }
    if (settings.microBreak.enabled && !current.settings.microBreak.enabled) {
      st = scheduler.restartCount(st, BreakKind.micro, now);
    }
    await _repo.saveSettings(settings);
    if (st != current.schedulerState) await _repo.saveSchedulerState(st);
    state = AsyncData(_session(settings, st));
  }

  Future<void> _updateState(
    SchedulerState Function(BreakSettings, SchedulerState, DateTime) change,
  ) async {
    final current = await future;
    final next = change(current.settings, current.schedulerState, _now());
    if (next != current.schedulerState) await _repo.saveSchedulerState(next);
    state = AsyncData(_session(current.settings, next));
  }

  BreakSession _session(BreakSettings settings, SchedulerState st) =>
      BreakSession(
        settings: settings,
        schedulerState: st,
        nextBreak: BreakScheduler(settings).nextBreak(st, _now()),
      );
}
