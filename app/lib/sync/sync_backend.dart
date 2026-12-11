import '../data/break_repository.dart';

/// A JSON document on the server with when it last changed on a device.
typedef RemoteDoc = ({Map<String, dynamic> data, DateTime changedAt});

/// Events downloaded from the server, with the server time of the newest.
typedef RemoteEvents = ({List<SyncedEvent> events, DateTime? cursor});

/// The two shared documents.
enum SyncDoc { settings, schedulerState }

/// The server side of sync (ADR 0007): the account and the shared data.
/// Implemented with Supabase; replaced by a fake in tests.
abstract interface class SyncBackend {
  /// Email of the signed-in account, or `null` when signed out.
  String? get email;

  /// Emits the email whenever the account changes (`null` on sign out).
  Stream<String?> get emailChanges;

  /// Emails a 6-digit sign-in code to [email]. Creates the account if needed.
  Future<void> sendCode(String email);

  /// Signs in with the code sent to [email]. Throws if it is wrong or
  /// expired.
  Future<void> verifyCode(String email, String code);

  Future<void> signOut();

  /// The shared document, or `null` if no device uploaded it yet.
  Future<RemoteDoc?> fetch(SyncDoc doc);

  /// Uploads [data] unless the server has a change newer than [changedAt].
  /// Returns whether it was stored.
  Future<bool> push(
    SyncDoc doc,
    Map<String, dynamic> data,
    DateTime changedAt,
    String device,
  );

  /// Uploads history events; events already there are ignored.
  Future<void> pushEvents(List<SyncedEvent> events);

  /// Events the server received at or after [since] (all if `null`).
  Future<RemoteEvents> fetchEvents(DateTime? since);

  /// Calls [onChange] when another device changes the shared data, until the
  /// returned function is called.
  void Function() listen(void Function() onChange);
}
