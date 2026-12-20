import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/provider_credential_datasource.dart';
import '../domain/entities/provider_credential_entity.dart';

/// Google's flow for installed apps: the browser signs in and redirects to a
/// temporary server on this computer, protected by PKCE and a random state.
class GoogleDesktopCredentialDatasource
    implements ProviderCredentialDatasource {
  const GoogleDesktopCredentialDatasource(
    this.dio, {
    required this.clientId,
    required this.clientSecret,
    required this.openBrowser,
    required this.completionMessage,
    this.authorizationUrl = 'https://accounts.google.com/o/oauth2/v2/auth',
    this.tokenUrl = 'https://oauth2.googleapis.com/token',
    this.timeout = const Duration(minutes: 3),
  });

  final Dio dio;
  final String clientId;
  final String clientSecret;
  final Future<void> Function(Uri url) openBrowser;
  final String Function() completionMessage;
  final String authorizationUrl;
  final String tokenUrl;
  final Duration timeout;

  @override
  Future<ProviderCredentialEntity> requestCredential() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

    try {
      final redirectUri = 'http://127.0.0.1:${server.port}';
      final state = _randomText();
      final codeVerifier = _randomText();
      final authorizationCode = _waitForCode(server, state).timeout(
        timeout,
        onTimeout: () => throw _createFailure(AuthFailureReasonEnum.cancelled),
      );

      await Future.wait([
        openBrowser(_authorizationUri(redirectUri, state, codeVerifier)),
        authorizationCode,
      ], eagerError: true);

      return await _exchangeCode(
        await authorizationCode,
        redirectUri,
        codeVerifier,
      );
    } finally {
      await server.close(force: true);
    }
  }

  Uri _authorizationUri(String redirectUri, String state, String codeVerifier) {
    return Uri.parse(authorizationUrl).replace(
      queryParameters: {
        'client_id': clientId,
        'redirect_uri': redirectUri,
        'response_type': 'code',
        'scope': 'openid email profile',
        'state': state,
        'code_challenge': _withoutPadding(
          sha256.convert(ascii.encode(codeVerifier)).bytes,
        ),
        'code_challenge_method': 'S256',
        'prompt': 'select_account',
      },
    );
  }

  Future<String> _waitForCode(HttpServer server, String state) async {
    await for (final request in server) {
      final params = request.uri.queryParameters;
      final isRedirectFromGoogle = params['state'] == state;

      if (isRedirectFromGoogle == false) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        continue;
      }

      request.response.headers.contentType = ContentType(
        'text',
        'plain',
        charset: 'utf-8',
      );
      request.response.write(completionMessage());
      await request.response.close();

      final code = params['code'] ?? '';

      if (code.isEmpty) {
        throw _createFailure(
          params['error'] == 'access_denied'
              ? AuthFailureReasonEnum.cancelled
              : AuthFailureReasonEnum.unknown,
          detail: params['error'] ?? '',
        );
      }

      return code;
    }

    throw _createFailure(AuthFailureReasonEnum.cancelled);
  }

  Future<ProviderCredentialEntity> _exchangeCode(
    String code,
    String redirectUri,
    String codeVerifier,
  ) async {
    final Response<Map<String, dynamic>> response;

    try {
      response = await dio.post<Map<String, dynamic>>(
        tokenUrl,
        data: {
          'client_id': clientId,
          'client_secret': clientSecret,
          'code': code,
          'code_verifier': codeVerifier,
          'grant_type': 'authorization_code',
          'redirect_uri': redirectUri,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
    } on DioException catch (e) {
      final wasRefusedByGoogle = e.response != null;

      throw _createFailure(
        wasRefusedByGoogle
            ? AuthFailureReasonEnum.unknown
            : AuthFailureReasonEnum.serverUnavailable,
        detail: '${e.response?.data ?? e.message ?? e.type.name}',
      );
    }

    return ProviderCredentialEntity(
      idToken: '${response.data?['id_token'] ?? ''}',
      accessToken: '${response.data?['access_token'] ?? ''}',
    );
  }

  String _randomText() {
    final random = Random.secure();

    return _withoutPadding(List.generate(32, (_) => random.nextInt(256)));
  }

  String _withoutPadding(List<int> bytes) =>
      base64UrlEncode(bytes).replaceAll('=', '');

  AuthFailure _createFailure(
    AuthFailureReasonEnum reason, {
    String detail = '',
  }) => AuthFailure(reason, StackTrace.current, detail: detail);
}
