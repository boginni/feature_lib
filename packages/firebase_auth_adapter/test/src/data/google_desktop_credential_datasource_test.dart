import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth_adapter/firebase_auth_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer google;
  late Map<String, String> exchange;

  setUp(() async {
    google = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    google.listen((request) async {
      exchange = Uri.splitQueryString(await utf8.decodeStream(request));
      request.response.headers.contentType = ContentType.json;
      request.response.write('{"id_token":"id","access_token":"access"}');
      await request.response.close();
    });
  });

  tearDown(() => google.close(force: true));

  GoogleDesktopCredentialDatasource sourceWith(
    Future<void> Function(Uri url) openBrowser, {
    Duration timeout = const Duration(seconds: 5),
  }) => GoogleDesktopCredentialDatasource(
    Dio(),
    clientId: 'client',
    clientSecret: 'secret',
    openBrowser: openBrowser,
    completionMessage: () => 'done',
    tokenUrl: 'http://127.0.0.1:${google.port}',
    timeout: timeout,
  );

  Future<Response<String>> redirect(Uri url, Map<String, String> answer) {
    final redirectUri = Uri.parse(url.queryParameters['redirect_uri']!);

    return Dio().getUri<String>(
      redirectUri.replace(queryParameters: answer),
      options: Options(validateStatus: (_) => true),
    );
  }

  Matcher failsWith(AuthFailureReasonEnum reason) =>
      throwsA(isA<AuthFailure>().having((f) => f.reason, 'reason', reason));

  test('given the user accepts when the browser redirects '
      'then exchanges the code with the matching PKCE verifier', () async {
    late Uri opened;
    late int forgedStatus;
    final source = sourceWith((url) async {
      opened = url;
      final forged = await redirect(url, {'state': 'other', 'code': 'forged'});
      forgedStatus = forged.statusCode!;
      await redirect(url, {
        'state': url.queryParameters['state']!,
        'code': 'real',
      });
    });

    final credential = await source.requestCredential();

    final challenge = base64UrlEncode(
      sha256.convert(ascii.encode(exchange['code_verifier']!)).bytes,
    ).replaceAll('=', '');
    expect(credential.idToken, 'id');
    expect(forgedStatus, 404);
    expect(exchange['code'], 'real');
    expect(opened.queryParameters['code_challenge'], challenge);
  });

  test('given the user refuses when the browser redirects '
      'then counts as cancelled', () async {
    final source = sourceWith((url) async {
      await redirect(url, {
        'state': url.queryParameters['state']!,
        'error': 'access_denied',
      });
    });

    await expectLater(
      source.requestCredential(),
      failsWith(AuthFailureReasonEnum.cancelled),
    );
  });

  test('given the browser is closed when the time is up '
      'then counts as cancelled', () async {
    final source = sourceWith(
      (_) async {},
      timeout: const Duration(milliseconds: 50),
    );

    await expectLater(
      source.requestCredential(),
      failsWith(AuthFailureReasonEnum.cancelled),
    );
  });
}
