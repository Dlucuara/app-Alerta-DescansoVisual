import 'dart:async';

import 'package:descansovisual/data/break_repository.dart';
import 'package:descansovisual/sync/sync_backend.dart';

/// The server side shared by several fake devices: one account's data,
/// stored with the same newest-wins rule as the SQL functions.
class FakeSyncServer {
  final docs = <SyncDoc, RemoteDoc>{};

  /// Push tokens by device, and the pushes sent: (to device, payload).
  final tokens = <String, String>{};
  final pushes = <(String, Map<String, Object?>)>[];
  final events = <({SyncedEvent event, DateTime createdAt})>[];
  final _listeners = <void Function(SyncDoc?, RemoteDoc?)>[];
  DateTime Function() clock = DateTime.now;

  /// Codes sent per email.
  final codes = <String, String>{};

  /// Accounts with a password.
  final passwords = <String, String>{};

  void _notify([SyncDoc? doc, RemoteDoc? row]) {
    for (final l in [..._listeners]) {
      l(doc, row);
    }
  }
}

/// One device's connection to [FakeSyncServer].
class FakeSyncBackend implements SyncBackend {
  FakeSyncBackend(this.server, {this._email});

  final FakeSyncServer server;
  String? _email;
  final _emails = StreamController<String?>.broadcast();

  /// When true every call fails, like with no connection.
  bool offline = false;

  /// When set, [sendCode] fails with it.
  SignInError? sendError;

  /// When set, [verifyCode] waits for it.
  Future<void>? verifyGate;

  /// When set, [fetchEvents] waits for it, like a slow connection.
  Future<void>? eventsGate;

  /// The token of each [sendCode].
  final captchaTokens = <String?>[];
  int verifies = 0;
  int pushes = 0;

  void _check() {
    if (offline) throw StateError('offline');
  }

  @override
  String? get email => _email;

  @override
  String? get userId => _email == null ? null : 'id-$_email';

  @override
  Stream<String?> get emailChanges => _emails.stream;

  @override
  Future<void> sendCode(String email, {String? captchaToken}) async {
    _check();
    captchaTokens.add(captchaToken);
    if (sendError case final e?) throw e;
    server.codes[email] = '123456';
  }

  @override
  Future<void> verifyCode(String email, String code) async {
    _check();
    verifies++;
    await verifyGate;
    // A code works once.
    if (server.codes[email] == code) {
      server.codes.remove(email);
      _email = email;
      _emails.add(email);
      return;
    }
    throw const SignInError(SignInErrorKind.wrongCode);
  }

  @override
  Future<void> signInWithPassword(
    String email,
    String password, {
    String? captchaToken,
  }) async {
    if (offline) throw const SignInError(SignInErrorKind.network);
    captchaTokens.add(captchaToken);
    if (server.passwords[email] != password) {
      throw const SignInError(SignInErrorKind.wrongCode);
    }
    _email = email;
    _emails.add(email);
  }

  @override
  Future<void> signOut() async {
    _email = null;
    _emails.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    _check();
    server
      ..docs.clear()
      ..tokens.clear()
      ..events.clear();
  }

  @override
  Future<RemoteDoc?> fetch(SyncDoc doc) async {
    _check();
    return server.docs[doc];
  }

  @override
  Future<bool> push(
    SyncDoc doc,
    Map<String, dynamic> data,
    DateTime changedAt,
    String device,
  ) async {
    _check();
    pushes++;
    final current = server.docs[doc];
    if (current != null && current.changedAt.isAfter(changedAt)) return false;
    final row = (data: data, changedAt: changedAt);
    server.docs[doc] = row;
    server._notify(doc, row);
    return true;
  }

  @override
  Future<void> pushEvents(List<SyncedEvent> events) async {
    _check();
    var added = false;
    for (final e in events) {
      if (server.events.any((s) => s.event.id == e.id)) continue;
      server.events.add((event: e, createdAt: server.clock()));
      added = true;
    }
    if (added) server._notify();
  }

  @override
  Future<RemoteEvents> fetchEvents(DateTime? since) async {
    _check();
    await eventsGate;
    final rows = server.events
        .where((e) => since == null || !e.createdAt.isBefore(since))
        .toList();
    return (
      events: [for (final r in rows) r.event],
      cursor: rows.isEmpty ? null : rows.last.createdAt,
    );
  }

  @override
  Future<void> savePushToken(String device, String token) async {
    _check();
    server.tokens[device] = token;
  }

  @override
  Future<void> deletePushToken(String device) async {
    _check();
    server.tokens.remove(device);
  }

  @override
  Future<bool> hasOtherPushDevice(String device) async {
    _check();
    return server.tokens.keys.any((d) => d != device);
  }

  @override
  Future<void> notifyDevices(
    String device,
    Map<String, Object?> payload,
  ) async {
    _check();
    for (final to in server.tokens.keys) {
      if (to != device) server.pushes.add((to, payload));
    }
  }

  @override
  void Function() listen(
    void Function(SyncDoc?, RemoteDoc?) onChange, {
    void Function()? onReconnect,
  }) {
    server._listeners.add(onChange);
    _onReconnect = onReconnect;
    return () {
      server._listeners.remove(onChange);
      _onReconnect = null;
    };
  }

  void Function()? _onReconnect;

  /// Simulates realtime coming back after a drop.
  void reconnect() => _onReconnect?.call();

  /// Simulates an error on the account stream (a failed token refresh).
  void accountError(Object error) => _emails.addError(error);
}
