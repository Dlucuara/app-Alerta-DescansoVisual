import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/sync/push_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const settings = BreakSettings();
  final nine = DateTime(2026, 12, 11, 9);
  int ms(DateTime t) => t.millisecondsSinceEpoch;

  test('the next break and what follows it', () {
    final p = pushPayload(
      settings,
      SchedulerState(lastActiveBreakAt: nine),
      nine.add(const Duration(minutes: 10)),
      changedAt: nine,
    );
    expect(p['changedAt'], ms(nine));
    expect(p['ongoing'], isNull);
    expect(p['next'], {
      'at': ms(DateTime(2026, 12, 11, 10)),
      'kind': 'active',
      'durationMs': 5 * 60 * 1000,
      'followUp': {
        'delayMs': 60 * 60 * 1000,
        'kind': 'active',
        'durationMs': 5 * 60 * 1000,
        'repeat': true,
      },
    });
  });

  test('the break in progress', () {
    final begun = DateTime(2026, 12, 11, 9, 30);
    final p = pushPayload(
      settings,
      SchedulerState(
        lastActiveBreakAt: nine,
        ongoingBreak: (
          kind: BreakKind.active,
          startedAt: begun,
          duration: const Duration(minutes: 5),
        ),
      ),
      begun.add(const Duration(minutes: 1)),
      changedAt: begun,
    );
    final ongoing = p['ongoing']! as Map;
    expect(ongoing['startedAt'], ms(begun));
    expect(ongoing['durationMs'], 5 * 60 * 1000);
    // After it, a full hour from its end.
    expect((ongoing['followUp']! as Map)['delayMs'], 60 * 60 * 1000);
  });

  test('a stopped timer has no next break', () {
    final p = pushPayload(
      settings,
      const SchedulerState(running: false),
      nine,
      changedAt: nine,
    );
    expect(p['next'], isNull);
    expect(p['ongoing'], isNull);
  });
}
