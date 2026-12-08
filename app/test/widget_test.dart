import 'package:flutter_test/flutter_test.dart';

import 'ui/fakes.dart';

void main() {
  testWidgets('app starts and shows the bottom navigation', (tester) async {
    await pumpApp(
      tester,
      repo: FakeBreakRepository(),
      clock: TestClock(DateTime(2026, 12, 7, 10)),
    );
    expect(find.text('Descanso Visual'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Historial'), findsOneWidget);
    await unmount(tester);
  });
}
