import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/providers.dart';
import '../platform/captcha.dart';
import '../platform/providers.dart';
import 'supabase_sync_backend.dart';
import 'sync_backend.dart';
import 'sync_config.dart';
import 'sync_service.dart';

/// The sync server, or `null` when the app was built without a Supabase
/// project (see [SyncConfig]) or it failed to start. Override in tests.
final syncBackendProvider = Provider<SyncBackend?>((ref) {
  if (!SyncConfig.isConfigured) return null;
  try {
    return SupabaseSyncBackend(Supabase.instance.client);
  } catch (_) {
    return null;
  }
});

/// Syncs with the user's other devices; `null` without a sync server. The
/// app shell starts it.
final syncServiceProvider = Provider<SyncService?>((ref) {
  final backend = ref.watch(syncBackendProvider);
  if (backend == null) return null;
  final alarms = ref.watch(breakAlarmsProvider);
  final service = SyncService(
    repo: ref.watch(breakRepositoryProvider),
    backend: backend,
    pushToken: alarms.isSupported ? alarms.pushToken : null,
    pushAccount: alarms.isSupported ? alarms.setPushAccount : null,
  );
  ref.onDispose(service.dispose);
  return service;
});

/// The check before asking for a sign-in code, or `null` when the server
/// does not need it. Override in tests.
final captchaProvider = Provider<CaptchaGate?>((ref) {
  final page = SyncConfig.captchaPage;
  if (page == null) return null;
  final gate = BrowserCaptcha(page);
  ref.onDispose(gate.cancel);
  return gate;
});

/// The email that signs in with a password (ADR 0013), or empty. Override in
/// tests.
final reviewEmailProvider = Provider<String>((ref) => SyncConfig.reviewEmail);

/// Where sync stands; `null` without a sync server.
final syncStatusProvider = StreamProvider<SyncStatus?>((ref) async* {
  final service = ref.watch(syncServiceProvider);
  if (service == null) {
    yield null;
    return;
  }
  yield service.status;
  yield* service.statusChanges;
});
