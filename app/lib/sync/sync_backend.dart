import '../data/break_repository.dart';

/// A JSON document on the server with when it last changed on a device.
typedef RemoteDoc = ({Map<String, dynamic> data, DateTime changedAt});

/// Events downloaded from the server, with the server time of the newest.
typedef RemoteEvents = ({List<SyncedEvent> events, DateTime? cursor});

/// Why signing in failed.
enum SignInErrorKind {
  /// No connection to the server.
  network,

  /// Too many codes asked for; the server limits emails per hour.
  rateLimited,

  /// The code is wrong or expired.
  wrongCode,

  /// The server wants a captcha, or did not accept it.
  captcha,

  /// Anything else; [SignInError.message] has the server's words.
  other,
}

/// Thrown by [SyncBackend.sendCode] and [SyncBackend.verifyCode].
class SignInError implements Exception {
  const SignInError(this.kind, [this.message = '']);

  final SignInErrorKind kind;
  final String message;

  @override
  String toString() => 'SignInError($kind, $message)';
}

/// The two shared documents.
enum SyncDoc { settings, schedulerState }

/// The server side of sync (ADR 0007): the account and the shared data.
/// Implemented with Supabase; replaced by a fake in tests.
abstract interface class SyncBackend {
  /// Email of the signed-in account, or `null` when signed out.
  String? get email;

  /// Id of the signed-in account, or `null` when signed out. Pushes carry
  /// the sender's id, and a device follows only its own account's.
  String? get userId;

  /// Emits the email whenever the account changes (`null` on sign out).
  Stream<String?> get emailChanges;

  /// Emails a sign-in code to [email]. Creates the account if needed.
  /// [captchaToken] proves that a person asks for it, when the server needs
  /// it. Throws a [SignInError].
  Future<void> sendCode(String email, {String? captchaToken});

  /// Signs in with the code sent to [email]. Throws a [SignInError].
  Future<void> verifyCode(String email, String code);

  /// Signs in to an account that has a password: the stores' test account
  /// (ADR 0013). Never creates one. Throws a [SignInError], with
  /// [SignInErrorKind.wrongCode] for a wrong password.
  Future<void> signInWithPassword(
    String email,
    String password, {
    String? captchaToken,
  });

  Future<void> signOut();

  /// Deletes the signed-in account and all its data on the server. The
  /// session here stays until [signOut].
  Future<void> deleteAccount();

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

  /// Stores this device's push token, so other devices can wake it.
  Future<void> savePushToken(String device, String token);

  /// Removes this device's push token, so the account stops waking it.
  Future<void> deletePushToken(String device);

  /// Whether the account has another device (not [device]) that can be woken
  /// by push: a phone or tablet.
  Future<bool> hasOtherPushDevice(String device);

  /// Sends [payload] by push to the account's other devices (not [device]).
  Future<void> notifyDevices(String device, Map<String, Object?> payload);

  /// Calls [onChange] when the shared data changes on the server, until the
  /// returned function is called. For the settings and the scheduler state
  /// it passes the new row, so it can be applied without downloading it;
  /// for anything else both are `null`.
  ///
  /// Changes made while the connection was down are not sent again:
  /// [onReconnect] is called each time listening resumes after a drop
  /// (not the first time), so the caller can download them.
  void Function() listen(
    void Function(SyncDoc? doc, RemoteDoc? row) onChange, {
    void Function()? onReconnect,
  });
}
