import 'package:descansovisual/data/break_repository.dart';
import 'package:descansovisual/platform/captcha.dart';

import 'dart:async';

import 'package:descansovisual/core/core.dart';
import 'package:descansovisual/sync/sync_backend.dart';
import 'package:descansovisual/sync/sync_codec.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../sync/fake_sync_backend.dart';
import 'fakes.dart';

const email = 'david@example.com';

class FakeCaptcha implements CaptchaGate {
  final languages = <String>[];
  Completer<String>? pending;

  @override
  Future<String> verify(String language) {
    languages.add(language);
    return (pending = Completer<String>()).future;
  }

  @override
  void cancel() => pending?.completeError(CaptchaFailure.cancelled);
}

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
    await tester.tap(find.byTooltip('Ajustes'));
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

    // The code goes as soon as the sixth digit is in.
    await tester.enterText(find.byKey(const ValueKey('syncCode')), '999999');
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('El código no es válido o ya caducó.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('syncCode')), '123456');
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

  testWidgets('with a captcha, the code waits for the check in the browser', (
    tester,
  ) async {
    final backend = FakeSyncBackend(server);
    final captcha = FakeCaptcha();
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      sync: backend,
      captcha: captcha,
    );
    await openSettings(tester);
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    await tap('Sincronizar dispositivos');
    await tester.enterText(find.byKey(const ValueKey('syncEmail')), email);
    await tap('Enviar código');
    expect(find.textContaining('Completa la comprobación'), findsOneWidget);
    expect(captcha.languages, ['es']);
    expect(backend.captchaTokens, isEmpty);

    // Cancelled: back to the email, with nothing sent and no error.
    await tap('Cancelar');
    expect(find.textContaining('Completa la comprobación'), findsNothing);
    expect(find.byKey(const ValueKey('syncEmail')), findsOneWidget);
    expect(backend.captchaTokens, isEmpty);

    await tap('Enviar código');
    captcha.pending!.completeError(CaptchaFailure.failed);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('No se pudo completar'), findsOneWidget);
    expect(backend.captchaTokens, isEmpty);

    await tap('Enviar código');
    captcha.pending!.complete('token');
    await tester.pump();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(backend.captchaTokens, ['token']);
    expect(find.textContaining('Te enviamos un código'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('the test account signs in with its password, not a code', (
    tester,
  ) async {
    const review = 'review@example.com';
    server.passwords[review] = 'secret';
    final backend = FakeSyncBackend(server);
    final captcha = FakeCaptcha();
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      sync: backend,
      captcha: captcha,
      reviewEmail: review,
    );
    await openSettings(tester);
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Future<void> enter(String password, {String? token}) async {
      await tester.enterText(
        find.byKey(const ValueKey('syncPassword')),
        password,
      );
      await tap('Entrar');
      if (token == null) return;
      captcha.pending!.complete(token);
      await tester.pump();
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    }

    await tap('Sincronizar dispositivos');
    await tester.enterText(
      find.byKey(const ValueKey('syncEmail')),
      'Review@example.com',
    );
    await tap('Enviar código');
    expect(server.codes, isEmpty);
    expect(captcha.languages, isEmpty);

    // Any other email still gets a code.
    await tap('Cambiar correo');
    expect(find.byKey(const ValueKey('syncEmail')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('syncEmail')), review);
    await tap('Enviar código');

    // The check in the browser can be cancelled.
    await enter('wrong');
    expect(find.textContaining('Después entras'), findsOneWidget);
    await tap('Cancelar');
    expect(find.byKey(const ValueKey('syncPassword')), findsOneWidget);
    expect(backend.captchaTokens, isEmpty);

    await enter('wrong', token: 'a');
    expect(find.text('La contraseña no es correcta.'), findsOneWidget);
    expect(backend.email, isNull);

    await enter('secret', token: 'b');
    expect(backend.captchaTokens, ['a', 'b']);
    expect(backend.email, review);
    expect(find.byKey(const ValueKey('syncPassword')), findsNothing);
    await unmount(tester);
  });

  testWidgets('deletes the account after asking, and keeps the history here', (
    tester,
  ) async {
    repo.events.add(
      BreakEvent(
        kind: BreakKind.active,
        outcome: BreakOutcome.completed,
        at: clock.now,
      ),
    );
    repo.eventIds.add(newSyncId());
    final backend = FakeSyncBackend(server, email: email);
    server.tokens['phone'] = 'token';
    await pumpApp(tester, repo: repo, clock: clock, sync: backend);
    await openSettings(tester);
    expect(server.events, isNotEmpty);

    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
    }

    await tap('Borrar mi cuenta');
    expect(find.textContaining(email), findsWidgets);
    await tap('Cancelar');
    expect(server.events, isNotEmpty);

    backend.offline = true;
    await tap('Borrar mi cuenta');
    await tap('Borrar');
    expect(find.textContaining('No se pudo borrar la cuenta'), findsOneWidget);
    expect(backend.email, email);

    backend.offline = false;
    await tap('Borrar');
    expect(find.text('¿Borrar tu cuenta?'), findsNothing);
    expect(find.text('Borrar mi cuenta'), findsNothing);
    expect(find.textContaining('Toca para entrar con tu correo'), findsOne);
    expect(backend.email, isNull);
    expect(server.events, isEmpty);
    expect(server.docs, isEmpty);
    expect(server.tokens, isEmpty);
    expect(repo.events, hasLength(1));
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
    // The sixth digit sends it; Enter and the button right after do not.
    await tester.enterText(find.byKey(const ValueKey('syncCode')), '123456');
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

  testWidgets('a break started on another device shows here for what is left', (
    tester,
  ) async {
    final started = DateTime(2026, 12, 7, 8, 30);
    repo.schedulerState = SchedulerState(lastActiveBreakAt: started);
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      sync: FakeSyncBackend(server, email: email),
    );
    await advance(tester, clock, const Duration(seconds: 2));
    expect(find.text('Pausa activa'), findsNothing);

    // "Start break now" on the PC, a minute ago.
    final begun = clock.now.subtract(const Duration(minutes: 1));
    await FakeSyncBackend(server, email: email).push(
      SyncDoc.schedulerState,
      schedulerStateToJson(
        SchedulerState(
          lastActiveBreakAt: started,
          ongoingBreak: (
            kind: BreakKind.active,
            startedAt: begun,
            duration: const Duration(minutes: 5),
          ),
        ),
      ),
      clock.now,
      'pc',
    );
    await advance(tester, clock, const Duration(seconds: 3));
    expect(find.text('Pausa activa'), findsOneWidget);

    // It ends with the PC's: 4 minutes left, not 5.
    await advance(tester, clock, const Duration(minutes: 4));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Pausa activa'), findsNothing);
    expect(repo.events.single.outcome, BreakOutcome.completed);
    expect(repo.schedulerState.ongoingBreak, isNull);
    await unmount(tester);
  });

  testWidgets('a break started here is shared with the other devices', (
    tester,
  ) async {
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      sync: FakeSyncBackend(server, email: email),
    );
    await tester.tap(find.text('Empezar descanso ahora'));
    await advance(tester, clock, const Duration(seconds: 2));
    final shared = schedulerStateFromJson(
      server.docs[SyncDoc.schedulerState]!.data,
    );
    expect(shared.ongoingBreak?.kind, BreakKind.active);
    expect(shared.ongoingBreak?.duration, const Duration(minutes: 5));
    await tester.tap(find.text('Saltar'));
    await advance(tester, clock, const Duration(seconds: 2));
    expect(
      schedulerStateFromJson(server.docs[SyncDoc.schedulerState]!.data)
          .ongoingBreak,
      isNull,
    );
    await unmount(tester);
  });

  testWidgets('the Android overlay closes when the break ends elsewhere', (
    tester,
  ) async {
    final alarms = FakeBreakAlarms()..overlay = true;
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      alarms: alarms,
      sync: FakeSyncBackend(server, email: email),
    );
    await advance(tester, clock, const Duration(seconds: 3));
    expect(alarms.startedPlan, isNotNull);

    final done = clock.now.add(const Duration(seconds: 5));
    await FakeSyncBackend(server, email: email).push(
      SyncDoc.schedulerState,
      schedulerStateToJson(SchedulerState(lastActiveBreakAt: done)),
      done,
      'pc',
    );
    await advance(tester, clock, const Duration(seconds: 3));
    expect(alarms.calls, contains('endBreak'));
    expect(alarms.startedPlan, isNull);
    expect(repo.events, isEmpty);
    await unmount(tester);
  });

  testWidgets('an overlay removed by push does not block later breaks', (
    tester,
  ) async {
    final alarms = FakeBreakAlarms()..overlay = true;
    repo.schedulerState = SchedulerState(
      lastActiveBreakAt: DateTime(2026, 12, 7, 8),
    );
    clock.now = DateTime(2026, 12, 7, 8, 59, 58);
    await pumpApp(
      tester,
      repo: repo,
      clock: clock,
      alarms: alarms,
      sync: FakeSyncBackend(server, email: email),
    );
    await advance(tester, clock, const Duration(seconds: 3));
    expect(alarms.startedPlan, isNotNull);
    // Android removed it (ended on another device) without a result.
    alarms.startedPlan = null;
    alarms.calls.clear();

    // Later the PC starts a break now.
    final begun = clock.now.add(const Duration(minutes: 10));
    clock.now = begun;
    await FakeSyncBackend(server, email: email).push(
      SyncDoc.schedulerState,
      schedulerStateToJson(
        SchedulerState(
          lastActiveBreakAt: begun.subtract(const Duration(minutes: 5)),
          ongoingBreak: (
            kind: BreakKind.active,
            startedAt: begun,
            duration: const Duration(minutes: 5),
          ),
        ),
      ),
      begun,
      'pc',
    );
    await advance(tester, clock, const Duration(seconds: 2));
    expect(alarms.calls, contains('startBreak'));
    expect(alarms.startedPlan, isNotNull);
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
