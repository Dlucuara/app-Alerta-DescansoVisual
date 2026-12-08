import 'package:descansovisual/ui/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts and shows the home screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DescansoVisualApp()));

    expect(find.text('Descanso Visual'), findsWidgets);
  });
}
