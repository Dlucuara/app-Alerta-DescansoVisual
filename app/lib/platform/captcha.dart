import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:app_links/app_links.dart';
import 'package:url_launcher/url_launcher.dart';

/// Proves to the server that a person asks for a sign-in code (ADR 0012).
abstract interface class CaptchaGate {
  /// Asks the user and returns the token for the server. Throws a
  /// [CaptchaFailure].
  Future<String> verify(String language);

  /// Stops waiting; [verify] fails with [CaptchaFailure.cancelled].
  void cancel();
}

enum CaptchaFailure implements Exception {
  cancelled,

  /// The browser did not open, or no answer came in time.
  failed,
}

/// Runs the check in the browser, on [page] (`site/captcha/`), which sends
/// the token back through [openReturn].
class BrowserCaptcha implements CaptchaGate {
  BrowserCaptcha(
    this.page, {
    this.openReturn = openCaptchaReturn,
    this.openPage = _launch,
    // A token is valid for five minutes.
    this.timeout = const Duration(minutes: 5),
  });

  final Uri page;
  final Future<CaptchaReturn> Function(Uri page, String language) openReturn;
  final Future<bool> Function(Uri url) openPage;
  final Duration timeout;

  Completer<String>? _pending;

  static Future<bool> _launch(Uri url) =>
      launchUrl(url, mode: LaunchMode.externalApplication);

  static String _newState() {
    final random = Random.secure();
    return base64Url
        .encode([for (var i = 0; i < 24; i++) random.nextInt(256)])
        .replaceAll('=', '');
  }

  @override
  Future<String> verify(String language) async {
    cancel();
    final pending = _pending = Completer<String>();
    // Cancelled before anyone waits for it: not an unhandled error.
    pending.future.ignore();
    final state = _newState();
    CaptchaReturn? back;
    try {
      back = await openReturn(page, language);
      back.listen((uri) {
        final token = uri.queryParameters['captcha'] ?? '';
        // Only the answer to this question: anything on this device can
        // call the return address.
        if (uri.queryParameters['state'] != state) return false;
        if (token.isEmpty || token.length > 2048) return false;
        if (!pending.isCompleted) pending.complete(token);
        return true;
      });
      if (!pending.isCompleted) {
        final opened = await openPage(
          page.replace(
            queryParameters: {
              'state': state,
              'to': back.target,
              'lang': language,
            },
          ),
        );
        if (!opened) throw CaptchaFailure.failed;
      }
      return await pending.future.timeout(timeout);
    } on CaptchaFailure {
      rethrow;
    } catch (_) {
      throw CaptchaFailure.failed;
    } finally {
      if (identical(_pending, pending)) _pending = null;
      await back?.close();
    }
  }

  @override
  void cancel() {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(CaptchaFailure.cancelled);
    }
  }
}

/// Where the page sends the result.
abstract interface class CaptchaReturn {
  /// The page's `to` parameter.
  String get target;

  /// Calls [onResult] with each address received; it returns whether the
  /// address was the expected one.
  void listen(bool Function(Uri uri) onResult);

  Future<void> close();
}

/// A link that opens the app on Android; elsewhere, a port on this computer.
Future<CaptchaReturn> openCaptchaReturn(Uri page, String language) async =>
    Platform.isAndroid
    ? LinkReturn(AppLinks().uriLinkStream)
    : await LoopbackReturn.open(page, language);

/// `com.dlucuara.descansovisual://captcha`, see `AndroidManifest.xml`. A
/// local port would not do: Android freezes the app behind the browser.
class LinkReturn implements CaptchaReturn {
  LinkReturn(this._links);

  final Stream<Uri> _links;
  StreamSubscription<Uri>? _sub;

  @override
  String get target => 'app';

  @override
  void listen(bool Function(Uri uri) onResult) {
    _sub = _links.listen((uri) {
      if (uri.host == 'captcha') onResult(uri);
    });
  }

  @override
  Future<void> close() async => _sub?.cancel();
}

/// A server that only this computer can reach, open while waiting.
class LoopbackReturn implements CaptchaReturn {
  LoopbackReturn._(this._server, this._page, this._language);

  static Future<LoopbackReturn> open(Uri page, String language) async =>
      LoopbackReturn._(
        await HttpServer.bind(InternetAddress.loopbackIPv4, 0),
        page,
        language,
      );

  final HttpServer _server;
  final Uri _page;
  final String _language;

  @override
  String get target => '${_server.port}';

  @override
  void listen(bool Function(Uri uri) onResult) {
    _server.listen((request) async {
      final response = request.response;
      if (request.method == 'GET' &&
          request.uri.path == '/captcha' &&
          onResult(request.uri)) {
        // Back to the page, which says it is done, so the token does not
        // stay in the address bar.
        response
          ..statusCode = HttpStatus.seeOther
          ..headers.set(
            HttpHeaders.locationHeader,
            '${_page.replace(queryParameters: {'done': '1', 'lang': _language})}',
          );
      } else {
        response.statusCode = HttpStatus.notFound;
      }
      try {
        await response.close();
      } catch (_) {
        // The browser went away.
      }
    });
  }

  /// Lets the answer being sent finish.
  @override
  Future<void> close() => _server.close();
}
