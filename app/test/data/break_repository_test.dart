import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/data/break_repository.dart';
import 'package:descansovisual/data/database.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BreakRepository repo;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BreakRepository(db);
  });

  tearDown(() => db.close());

  group('settings', () {
    test('defaults when nothing was saved', () async {
      expect(await repo.loadSettings(), const BreakSettings());
    });

    test('round trip and overwrite keep a single row', () async {
      const base = BreakSettings();
      final custom = base.copyWith(
        activeBreak: base.activeBreak.copyWith(
          interval: const Duration(minutes: 45),
          duration: const Duration(minutes: 3),
        ),
        microBreak: base.microBreak.copyWith(enabled: true),
        activeHours: const ActiveHours(
          start: DayTime(22, 30),
          end: DayTime(6, 15),
        ),
        snoozeDuration: const Duration(minutes: 10),
        maxConsecutiveSnoozes: 1,
        microSkipMargin: const Duration(minutes: 2),
      );
      await repo.saveSettings(base);
      await repo.saveSettings(custom);

      expect(await repo.loadSettings(), custom);
      expect(await db.select(db.settingsTable).get(), hasLength(1));
    });

    test('rejects invalid settings', () async {
      const base = BreakSettings();
      final invalid = base.copyWith(
        activeBreak: base.activeBreak.copyWith(
          interval: const Duration(minutes: 5),
        ),
      );
      expect(() => repo.saveSettings(invalid), throwsArgumentError);
    });

    test('watchSettings emits defaults, then saved values', () async {
      final custom = const BreakSettings().copyWith(maxConsecutiveSnoozes: 0);
      final expectation = expectLater(
        repo.watchSettings(),
        emitsInOrder([const BreakSettings(), custom]),
      );
      await pumpEventQueue();
      await repo.saveSettings(custom);
      await expectation;
    });
  });

  test('single-row tables reject any id other than 1', () async {
    await expectLater(
      db.customStatement(
        'INSERT INTO scheduler_state (id, consecutive_snoozes, '
        'paused_indefinitely) VALUES (2, 0, 0)',
      ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('upgrades a schema 1 database to the latest schema', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE settings (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              active_enabled INTEGER NOT NULL,
              active_interval_seconds INTEGER NOT NULL,
              active_duration_seconds INTEGER NOT NULL,
              micro_enabled INTEGER NOT NULL,
              micro_interval_seconds INTEGER NOT NULL,
              micro_duration_seconds INTEGER NOT NULL,
              active_hours_start_minutes INTEGER NOT NULL,
              active_hours_end_minutes INTEGER NOT NULL,
              snooze_seconds INTEGER NOT NULL,
              max_consecutive_snoozes INTEGER NOT NULL,
              micro_skip_margin_seconds INTEGER NOT NULL
            )''');
          raw.execute('''
            INSERT INTO settings VALUES
              (1, 1, 2700, 300, 0, 1200, 20, 540, 1020, 300, 2, 300)''');
          raw.execute('''
            CREATE TABLE scheduler_state (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              last_active_break_at INTEGER NULL,
              last_micro_break_at INTEGER NULL,
              snooze_kind TEXT NULL,
              snooze_until INTEGER NULL,
              consecutive_snoozes INTEGER NOT NULL,
              paused_until INTEGER NULL,
              paused_indefinitely INTEGER NOT NULL
            )''');
          raw.execute('''
            INSERT INTO scheduler_state VALUES
              (1, 1796634000, NULL, NULL, NULL, 0, NULL, 0)''');
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(old.close);

    final settings = await BreakRepository(old).loadSettings();
    expect(settings.activeBreak.interval, const Duration(minutes: 45));
    expect(settings.activeHours.start, const DayTime(9, 0));
    expect(settings.activeHours.enabled, isFalse);
    expect(await BreakRepository(old).loadAppearance(), const Appearance());
    final st = await BreakRepository(old).loadSchedulerState();
    expect(st.lastActiveBreakAt, isNotNull);
    expect(st.pausedAt, isNull);
    // Migrated timers wait for "Start".
    expect(st.running, isFalse);
    expect(await BreakRepository(old).loadStartWithSystem(), isTrue);
  });

  test('migrates the appearance from schema 5, keeping the choices', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE appearance (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              dark_mode INTEGER NOT NULL,
              accent TEXT NOT NULL
            )''');
          raw.execute("INSERT INTO appearance VALUES (1, 1, 'red')");
          raw.execute('''
            CREATE TABLE scheduler_state (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              last_active_break_at INTEGER NULL,
              last_micro_break_at INTEGER NULL,
              snooze_kind TEXT NULL,
              snooze_until INTEGER NULL,
              consecutive_snoozes INTEGER NOT NULL,
              paused_at INTEGER NULL,
              paused_until INTEGER NULL,
              paused_indefinitely INTEGER NOT NULL
            )''');
          raw.execute('''
            INSERT INTO scheduler_state VALUES
              (1, 1796634000, NULL, NULL, NULL, 0, NULL, NULL, 0)''');
          raw.execute('PRAGMA user_version = 5');
        },
      ),
    );
    addTearDown(old.close);

    expect(
      await BreakRepository(old).loadAppearance(),
      const Appearance(darkMode: true, accent: AccentColor.red),
    );
    final st = await BreakRepository(old).loadSchedulerState();
    expect(st.lastActiveBreakAt, isNotNull);
    expect(st.running, isFalse);
  });

  test('start with system defaults to true and round trips', () async {
    expect(await repo.loadStartWithSystem(), isTrue);
    final expectation = expectLater(
      repo.watchStartWithSystem(),
      emitsInOrder([true, false]),
    );
    await pumpEventQueue();
    await repo.saveStartWithSystem(false);
    await expectation;
    expect(await repo.loadStartWithSystem(), isFalse);
  });

  group('appearance', () {
    test('defaults to light and teal', () async {
      expect(await repo.loadAppearance(), const Appearance());
    });

    test('round trip and watch', () async {
      const look = Appearance(
        darkMode: true,
        accent: AccentColor.amber,
        timerStyle: TimerStyle.retro,
      );
      final expectation = expectLater(
        repo.watchAppearance(),
        emitsInOrder([const Appearance(), look]),
      );
      await pumpEventQueue();
      await repo.saveAppearance(look);
      await expectation;
      expect(await repo.loadAppearance(), look);
    });
  });

  group('scheduler state', () {
    test('stopped on first launch', () async {
      expect(
        await repo.loadSchedulerState(),
        const SchedulerState(running: false),
      );
    });

    test('round trip, including snooze and pause, then clearing', () async {
      final state = SchedulerState(
        lastActiveBreakAt: DateTime(2026, 12, 7, 9, 5),
        lastMicroBreakAt: DateTime(2026, 12, 7, 9, 25),
        snooze: (kind: BreakKind.micro, until: DateTime(2026, 12, 7, 9, 50)),
        consecutiveSnoozes: 1,
        pausedAt: DateTime(2026, 12, 7, 7),
        pausedUntil: DateTime(2026, 12, 7, 8),
        pausedIndefinitely: true,
        running: false,
      );
      await repo.saveSchedulerState(state);
      expect(await repo.loadSchedulerState(), state);

      await repo.saveSchedulerState(const SchedulerState());
      expect(await repo.loadSchedulerState(), const SchedulerState());
      expect(await db.select(db.schedulerStateTable).get(), hasLength(1));
    });
  });

  group('history (RF-09)', () {
    BreakEvent event(BreakOutcome outcome, DateTime at) =>
        BreakEvent(kind: BreakKind.active, outcome: outcome, at: at);

    test('returns only the events of the given day, oldest first', () async {
      final late = event(BreakOutcome.skipped, DateTime(2026, 12, 7, 21));
      final early = event(BreakOutcome.completed, DateTime(2026, 12, 7, 9));
      await repo.addEvent(
        event(BreakOutcome.completed, DateTime(2026, 12, 6, 23, 59)),
      );
      await repo.addEvent(late);
      await repo.addEvent(early);
      await repo.addEvent(event(BreakOutcome.snoozed, DateTime(2026, 12, 8)));

      expect(await repo.eventsOn(DateTime(2026, 12, 7, 15)), [early, late]);
    });

    test('watchEventsOn emits when an event is added', () async {
      final day = DateTime(2026, 12, 7);
      final e = event(BreakOutcome.interrupted, DateTime(2026, 12, 7, 10));
      final expectation = expectLater(
        repo.watchEventsOn(day),
        emitsInOrder([
          isEmpty,
          [e],
        ]),
      );
      await pumpEventQueue();
      await repo.addEvent(e);
      await expectation;
    });
  });
}
