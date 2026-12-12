import 'dart:async';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/sync/sync_backend.dart';
import 'package:descansovisual/sync/sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../sync/fake_sync_backend.dart';
import 'fakes.dart';

const email = 'david@example.com';

void main() {
  late FakeBreakRepository repo;
  late TestClock clock;
  late FakeSyncServer server;

  setUp(() {
    repo = FakeBreakRepository();
    clock = TestClock(DateTime(2026, 12, 7, 8, 30));
    repo.now = clock.call;
    server = FakeSyncServer()..clock = clock.call;
  });

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
  }

  testWidgets('without a sync server there is no sync option', (tester) async {
    await pumpApp(tester, repo: repo, clock: clock);
    await openSettings(tester);
    expect(find.text('Sincronizar dispositivos'), findsNothing);
    await unmount(tester);
  });

  testWidgets('sign in with an emailed code', (tester) async {
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      sync: FakeSyncBackend(server),
    );
    await openSettings(tester);
    await tester.tap(find.text('Sincronizar dispositivos'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Entrar con tu correo'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('syncEmail')), 'david');
    await tester.tap(find.text('Enviar código'));
    await tester.pump();
    expect(find.text('Escribe un correo válido.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('syncEmail')), email);
    await tester.tap(find.text('Enviar código'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.textContaining('Te enviamos un código a $email'), findsOne);

    await tester.enterText(find.byKey(const ValueKey('syncCode')), '999999');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('El código no es válido o ya caducó.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('syncCode')), '123456');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Entrar con tu correo'), findsNothing);
    expect(find.text('$email · al día'), findsOneWidget);
    // This device's settings and countdown are now the account's.
    expect(server.docs[SyncDoc.schedulerState], isNotNull);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.textContaining('Toca para entrar con tu correo'), findsOne);
    await unmount(tester);
  });

  testWidgets('the code is checked once, even if submitted twice', (
    tester,
  ) async {
    final backend = FakeSyncBackend(server);
    final gate = Completer<void>();
    backend.verifyGate = gate.future;
    await pumpApp(tester, repo: repo, clock: clock, sync: backend);
    await openSettings(tester);
    await tester.tap(find.text('Sincronizar dispositivos'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.enterText(find.byKey(const ValueKey('syncEmail')), email);
    await tester.tap(find.text('Enviar código'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.enterText(find.byKey(const ValueKey('syncCode')), '123456');

    // Enter and the button at once.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.tap(find.text('Entrar'), warnIfMissed: false);
    await tester.pump();
    expect(backend.verifies, 1);

    gate.complete();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('El código no es válido o ya caducó.'), findsNothing);
    expect(find.text('Entrar con tu correo'), findsNothing);
    expect(find.text('$email · al día'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a failed code request says why', (tester) async {
    final backend = FakeSyncBackend(server)
      ..sendError = const SignInError(SignInErrorKind.rateLimited);
    await pumpApp(tester, repo: repo, clock: clock, sync: backend);
    await openSettings(tester);
    await tester.tap(find.text('Sincronizar dispositivos'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.enterText(find.byKey(const ValueKey('syncEmail')), email);
    await tester.tap(find.text('Enviar código'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.textContaining('Se pidieron demasiados códigos'), findsOne);

    backend.sendError = const SignInError(
      SignInErrorKind.other,
      'Error sending confirmation email',
    );
    await tester.tap(find.text('Enviar código'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(
      find.text('El servidor respondió: Error sending confirmation email'),
      findsOne,
    );
    await unmount(tester);
  });

  testWidgets('a break completed on another device closes here', (
    tester,
  ) async {
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      sync: FakeSyncBackend(server, email: email),
    );
    await advance(tester, clock, const Duration(seconds: 3));
    expect(find.text('Pausa activa'), findsOneWidget);

    // The phone completes the same break.
    final done = clock.now.add(const Duration(seconds: 5));
    await FakeSyncBackend(server, email: email).push(
      SyncDoc.schedulerState,
      schedulerStateToJson(SchedulerState(lastActiveBreakAt: done)),
      done,
      'phone',
    );
    await advance(tester, clock, const Duration(seconds: 3));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Pausa activa'), findsNothing);
    expect(find.text('Próxima pausa activa'), findsOneWidget);
    expect(repo.schedulerState.lastActiveBreakAt, done);
    // Recorded by the phone, not here.
    expect(repo.events, isEmpty);
    await unmount(tester);
  });
}
