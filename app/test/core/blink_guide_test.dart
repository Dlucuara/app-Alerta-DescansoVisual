import 'package:descansovisual/core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const five = Duration(minutes: 5);
  final nine = DateTime(2026, 12, 7, 9);

  test('15 cycles of close, squeeze and open after five seconds', () {
    BlinkStep step(int seconds) =>
        BlinkGuide.at(Duration(seconds: seconds)).step;
    expect(BlinkGuide.length, const Duration(seconds: 95));
    expect(step(4), BlinkStep.prepare);
    expect(
      [for (var s = 5; s < 13; s += 2) step(s)],
      [BlinkStep.close, BlinkStep.squeeze, BlinkStep.open, BlinkStep.close],
    );
    expect(BlinkGuide.at(const Duration(seconds: 5)).repetition, 1);
    expect(BlinkGuide.at(const Duration(seconds: 94)).repetition, 15);
    expect(step(95), BlinkStep.done);
  });

  test('the lids close, stay closed and open', () {
    double closed(int ms) =>
        BlinkGuide.at(BlinkGuide.prepare + Duration(milliseconds: ms)).closed;
    expect(closed(0), 0);
    expect(closed(350), closeTo(0.5, 0.01));
    expect(closed(1000), 1);
    expect(closed(3000), 1);
    expect(closed(4350), closeTo(0.5, 0.01));
    expect(closed(5000), 0);
  });

  test('in a day of hourly breaks: the first, fourth and seventh', () {
    var shown = <DateTime>[];
    final guided = <int>[];
    for (var i = 0; i < 12; i++) {
      final at = nine.add(Duration(minutes: 65 * i));
      if (BlinkGuide.isDue(shown, at, duration: five)) {
        guided.add(i + 1);
        shown = BlinkGuide.decode(
          BlinkGuide.encode(BlinkGuide.remember(shown, at)),
        );
      }
    }
    expect(guided, [1, 4, 7]);
    // The next morning it starts over.
    expect(
      BlinkGuide.isDue(
        shown,
        nine.add(const Duration(days: 1)),
        duration: five,
      ),
      isTrue,
    );
  });

  test('not in short breaks', () {
    bool due(Duration d) => BlinkGuide.isDue(const [], nine, duration: d);
    expect(due(const Duration(minutes: 2)), isFalse);
    // The screen may take a moment to show.
    expect(due(const Duration(minutes: 2, seconds: 58)), isTrue);
  });

  test('ignores times ahead of the clock and text that is not times', () {
    final ahead = [nine.add(const Duration(days: 2))];
    expect(BlinkGuide.isDue(ahead, nine, duration: five), isTrue);
    expect(BlinkGuide.decode(''), isEmpty);
    expect(BlinkGuide.decode('x,99999999999999999,5'), [
      DateTime.fromMillisecondsSinceEpoch(5),
    ]);
  });
}
