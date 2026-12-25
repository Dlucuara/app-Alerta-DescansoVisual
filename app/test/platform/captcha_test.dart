import 'dart:async';
import 'dart:io';

import 'package:descansovisual/platform/captcha.dart';
import 'package:descansovisual/sync/sync_config.dart';
import 'package:flutter_test/flutter_test.dart';

final page = Uri.parse('https://example.com/captcha/');

/// GETs [url] like the browser, without following redirects.
Future<HttpClientResponse> visit(Uri url) async {
  final client = HttpClient();
  final request = await client.getUrl(url);
  request.followRedirects = false;
  final response = await request.close();
  await response.drain<void>();
  client.close();
  return response;
}

void main() {
  Uri answer(Uri opened, {String? state, String token = 'token'}) => Uri(
    scheme: 'http',
    host: '127.0.0.1',
    port: int.parse(opened.queryParameters['to']!),
    path: '/captcha',
    queryParameters: {
      'state': state ?? opened.queryParameters['state'],
      'captcha': token,
    },
  );

  group('on this computer', () {
    late Completer<Uri> opened;
    late BrowserCaptcha captcha;

    setUp(() {
      opened = Completer<Uri>();
      captcha = BrowserCaptcha(
        page,
        openReturn: LoopbackReturn.open,
        openPage: (url) async {
          opened.complete(url);
          return true;
        },
      );
    });

    test('returns the token and sends the browser to the last page', () async {
      final token = captcha.verify('es');
      final url = await opened.future;
      expect(url.host, 'example.com');
      expect(url.queryParameters['lang'], 'es');
      expect(url.queryParameters['state']!.length, greaterThanOrEqualTo(16));

      final response = await visit(answer(url));
      expect(response.statusCode, HttpStatus.seeOther);
      expect(
        response.headers.value(HttpHeaders.locationHeader),
        'https://example.com/captcha/?done=1&lang=es',
      );
      expect(await token, 'token');
      // Nothing listens afterwards.
      await expectLater(visit(answer(url)), throwsA(isA<SocketException>()));
    });

    test('ignores anything but the answer to its question', () async {
      final token = captcha.verify('es');
      final url = await opened.future;
      for (final bad in [
        answer(url, state: 'other'),
        answer(url, token: ''),
        answer(url, token: 'x' * 3000),
        answer(url).replace(path: '/'),
      ]) {
        expect((await visit(bad)).statusCode, HttpStatus.notFound);
      }
      await visit(answer(url, token: 'good'));
      expect(await token, 'good');
    });

    test('cancelling stops waiting', () async {
      final token = expectLater(
        captcha.verify('es'),
        throwsA(CaptchaFailure.cancelled),
      );
      await opened.future;
      captcha.cancel();
      await token;
    });
  });

  test('fails when the browser does not open or nobody answers', () async {
    await expectLater(
      BrowserCaptcha(page, openPage: (_) async => false).verify('es'),
      throwsA(CaptchaFailure.failed),
    );
    await expectLater(
      BrowserCaptcha(
        page,
        openPage: (_) async => true,
        timeout: const Duration(milliseconds: 50),
      ).verify('es'),
      throwsA(CaptchaFailure.failed),
    );
  });

  test('takes the token from the link that opens the app', () async {
    final links = StreamController<Uri>.broadcast();
    addTearDown(links.close);
    final opened = Completer<Uri>();
    final token = BrowserCaptcha(
      page,
      openReturn: (_, _) async => LinkReturn(links.stream),
      openPage: (url) async {
        opened.complete(url);
        return true;
      },
    ).verify('es');
    final url = await opened.future;
    expect(url.queryParameters['to'], 'app');
    Uri link(String host, String state) => Uri(
      scheme: 'com.dlucuara.descansovisual',
      host: host,
      queryParameters: {'state': state, 'captcha': 'token'},
    );
    links
      ..add(link('captcha', 'other'))
      ..add(link('captcha', url.queryParameters['state']!));
    expect(await token, 'token');
  });

  test('only an https page counts as configured', () {
    expect(SyncConfig.captchaPageFrom(''), isNull);
    expect(SyncConfig.captchaPageFrom('http://example.com/'), isNull);
    expect(SyncConfig.captchaPageFrom('https://example.com/captcha/'), page);
  });
}
