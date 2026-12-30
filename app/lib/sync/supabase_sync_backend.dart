import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/core.dart';
import '../data/break_repository.dart';
import 'sync_backend.dart';

/// [SyncBackend] on Supabase. Tables and functions:
/// `supabase/migrations/*_sync.sql`.
class SupabaseSyncBackend implements SyncBackend {
  SupabaseSyncBackend(this._client);

  final SupabaseClient _client;

  /// Rows per page when downloading the history.
  static const _pageSize = 500;

  static String _table(SyncDoc doc) => switch (doc) {
    SyncDoc.settings => 'sync_settings',
    SyncDoc.schedulerState => 'sync_scheduler_state',
  };

  static String _pushFunction(SyncDoc doc) => switch (doc) {
    SyncDoc.settings => 'push_settings',
    SyncDoc.schedulerState => 'push_scheduler_state',
  };

  @override
  String? get email => _client.auth.currentUser?.email;

  @override
  String? get userId => _client.auth.currentUser?.id;

  @override
  Stream<String?> get emailChanges =>
      _client.auth.onAuthStateChange.map((s) => s.session?.user.email);

  @override
  Future<void> sendCode(String email, {String? captchaToken}) => _signIn(
    () => _client.auth.signInWithOtp(
      email: email,
      shouldCreateUser: true,
      captchaToken: captchaToken,
    ),
  );

  @override
  Future<void> verifyCode(String email, String code) => _signIn(
    () =>
        _client.auth.verifyOTP(email: email, token: code, type: OtpType.email),
  );

  @override
  Future<void> signInWithPassword(
    String email,
    String password, {
    String? captchaToken,
  }) => _signIn(
    () => _client.auth.signInWithPassword(
      email: email,
      password: password,
      captchaToken: captchaToken,
    ),
  );

  /// The settings or state row carried by a realtime change, if complete.
  static RemoteDoc? _row(PostgresChangePayload payload) {
    final record = payload.newRecord;
    final data = record['data'];
    final changedAt = record['changed_at'];
    if (data is! Map || changedAt is! String) return null;
    return (
      data: Map<String, dynamic>.from(data),
      changedAt: DateTime.parse(changedAt).toLocal(),
    );
  }

  /// The `message` of a JSON error body, or [body] itself.
  static String _serverMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['message'] is String) {
        return decoded['message'] as String;
      }
    } on FormatException {
      // Not JSON.
    }
    return body;
  }

  /// Runs a sign-in call and turns its failure into a [SignInError].
  static Future<void> _signIn(Future<Object?> Function() call) async {
    try {
      await call();
    } on AuthRetryableFetchException catch (e) {
      debugPrint('Sync sign-in: $e');
      // Without a status the server was not reached; with one (5xx) it
      // answered with an error, sent as JSON in the message.
      if (e.statusCode == null) {
        throw SignInError(SignInErrorKind.network, e.message);
      }
      throw SignInError(SignInErrorKind.other, _serverMessage(e.message));
    } on AuthException catch (e) {
      debugPrint('Sync sign-in: $e');
      final kind = switch ((e.code, e.statusCode)) {
        ('over_email_send_rate_limit' || 'over_request_rate_limit', _) ||
        (_, '429') => SignInErrorKind.rateLimited,
        ('captcha_failed', _) => SignInErrorKind.captcha,
        ('otp_expired' || 'invalid_credentials', _) ||
        (_, '403') => SignInErrorKind.wrongCode,
        _ => SignInErrorKind.other,
      };
      throw SignInError(kind, e.message);
    } catch (e) {
      debugPrint('Sync sign-in: $e');
      throw SignInError(SignInErrorKind.network, '$e');
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Future<void> deleteAccount() => _client.rpc<void>('delete_account');

  @override
  Future<RemoteDoc?> fetch(SyncDoc doc) async {
    final row = await _client
        .from(_table(doc))
        .select('data, changed_at')
        .maybeSingle();
    if (row == null) return null;
    return (
      data: Map<String, dynamic>.from(row['data'] as Map),
      changedAt: DateTime.parse(row['changed_at'] as String).toLocal(),
    );
  }

  @override
  Future<bool> push(
    SyncDoc doc,
    Map<String, dynamic> data,
    DateTime changedAt,
    String device,
  ) async {
    final stored = await _client.rpc<bool>(
      _pushFunction(doc),
      params: {
        'p_data': data,
        'p_changed_at': changedAt.toUtc().toIso8601String(),
        'p_device': device,
      },
    );
    return stored;
  }

  @override
  Future<void> pushEvents(List<SyncedEvent> events) async {
    if (events.isEmpty) return;
    await _client.from('break_events').upsert([
      for (final (:id, :event) in events)
        {
          'id': id,
          'kind': event.kind.name,
          'outcome': event.outcome.name,
          'at': event.at.toUtc().toIso8601String(),
        },
    ], ignoreDuplicates: true);
  }

  @override
  Future<RemoteEvents> fetchEvents(DateTime? since) async {
    final events = <SyncedEvent>[];
    DateTime? cursor;
    for (var from = 0; ; from += _pageSize) {
      var query = _client
          .from('break_events')
          .select('id, kind, outcome, at, created_at');
      if (since != null) {
        query = query.gte('created_at', since.toUtc().toIso8601String());
      }
      final rows = await query
          .order('created_at')
          .order('id')
          .range(from, from + _pageSize - 1);
      for (final r in rows) {
        final kind = BreakKind.values.asNameMap()[r['kind']];
        final outcome = BreakOutcome.values.asNameMap()[r['outcome']];
        final created = DateTime.parse(r['created_at'] as String).toLocal();
        cursor = created;
        if (kind == null || outcome == null) continue;
        events.add((
          id: r['id'] as String,
          event: BreakEvent(
            kind: kind,
            outcome: outcome,
            at: DateTime.parse(r['at'] as String).toLocal(),
          ),
        ));
      }
      if (rows.length < _pageSize) break;
    }
    return (events: events, cursor: cursor);
  }

  @override
  Future<void> savePushToken(String device, String token) async {
    await _client.from('push_tokens').upsert({
      'device_id': device,
      'token': token,
      'platform': 'android',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,device_id');
  }

  @override
  Future<void> deletePushToken(String device) async {
    // Row level security limits the delete to this account's rows.
    await _client.from('push_tokens').delete().eq('device_id', device);
  }

  @override
  Future<bool> hasOtherPushDevice(String device) async {
    // Row level security limits the rows to this account's.
    final rows = await _client
        .from('push_tokens')
        .select('device_id')
        .neq('device_id', device)
        .limit(1);
    return rows.isNotEmpty;
  }

  @override
  Future<void> notifyDevices(
    String device,
    Map<String, Object?> payload,
  ) async {
    final res = await _client.functions.invoke(
      'notify-devices',
      body: {'device': device, 'plan': payload},
    );
    debugPrint('Sync push: ${res.status} ${res.data}');
  }

  @override
  void Function() listen(
    void Function(SyncDoc? doc, RemoteDoc? row) onChange, {
    void Function()? onReconnect,
  }) {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return () {};
    final filter = PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'user_id',
      value: userId,
    );
    var channel = _client.channel('sync-$userId');
    const tables = {
      'sync_settings': SyncDoc.settings,
      'sync_scheduler_state': SyncDoc.schedulerState,
      'break_events': null,
    };
    for (final MapEntry(key: table, value: doc) in tables.entries) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: filter,
        callback: (payload) =>
            onChange(doc, doc == null ? null : _row(payload)),
      );
    }
    var subscribedBefore = false;
    channel.subscribe((status, error) {
      debugPrint('Sync realtime: $status${error == null ? '' : ' $error'}');
      if (status != RealtimeSubscribeStatus.subscribed) return;
      if (subscribedBefore) onReconnect?.call();
      subscribedBefore = true;
    });
    return () => _client.removeChannel(channel);
  }
}
