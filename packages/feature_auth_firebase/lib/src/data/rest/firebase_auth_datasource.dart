import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/entities/firebase_auth_settings_entity.dart';
import '../../domain/entities/provider_credential_entity.dart';
import 'firebase_failure_reasons.dart';

class FirebaseAuthDatasource {
  const FirebaseAuthDatasource(
    this.dio, {
    required this.settings,
    this.languageCode,
    this.clock = DateTime.now,
  });

  final Dio dio;
  final FirebaseAuthSettingsEntity settings;
  final String Function()? languageCode;
  final DateTime Function() clock;

  Future<AuthTokensEntity> signUp(String email, String password) async {
    final response = await _postToIdentity('accounts:signUp', {
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });

    return _tokensFrom(
      response,
      AuthUserEntity(id: _readId(response), email: email),
    );
  }

  Future<AuthTokensEntity> signUpAsGuest() async {
    final response = await _postToIdentity('accounts:signUp', {
      'returnSecureToken': true,
    });

    return _tokensFrom(
      response,
      AuthUserEntity(id: _readId(response), isGuest: true),
    );
  }

  Future<AuthTokensEntity> linkEmailPassword(
    String accessToken,
    String email,
    String password,
  ) async {
    final response = await _postToIdentity('accounts:signUp', {
      'idToken': accessToken,
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });

    return _tokensFrom(
      response,
      AuthUserEntity(id: _readId(response), email: email),
    );
  }

  Future<AuthTokensEntity> signInWithPassword(
    String email,
    String password,
  ) async {
    return _tokensWithFetchedUser(
      await _postToIdentity('accounts:signInWithPassword', {
        'email': email,
        'password': password,
        'returnSecureToken': true,
      }),
    );
  }

  Future<AuthTokensEntity> signInWithCustomToken(String customToken) async {
    return _tokensWithFetchedUser(
      await _postToIdentity('accounts:signInWithCustomToken', {
        'token': customToken,
        'returnSecureToken': true,
      }),
    );
  }

  Future<AuthTokensEntity> signInWithPhoneNumber(
    String sessionInfo,
    String code,
  ) async {
    return _tokensWithFetchedUser(
      await _postToIdentity('accounts:signInWithPhoneNumber', {
        'sessionInfo': sessionInfo,
        'code': code,
      }),
    );
  }

  Future<AuthTokensEntity> signInWithProvider(
    String providerId,
    ProviderCredentialEntity credential,
  ) async {
    final postBody = Uri(
      queryParameters: {
        'providerId': providerId,
        if (credential.idToken.isNotEmpty) 'id_token': credential.idToken,
        if (credential.accessToken.isNotEmpty)
          'access_token': credential.accessToken,
        if (credential.nonce.isNotEmpty) 'nonce': credential.nonce,
      },
    ).query;

    final response = await _postToIdentity('accounts:signInWithIdp', {
      'postBody': postBody,
      'requestUri': 'http://localhost',
      'returnSecureToken': true,
      'returnIdpCredential': true,
    });

    if (response['needConfirmation'] == true) {
      throw AuthFailure(
        AuthFailureReasonEnum.accountExistsWithAnotherProvider,
        StackTrace.current,
      );
    }

    final errorMessage = _toText(response['errorMessage']);

    if (errorMessage.isNotEmpty) {
      throw _failureFrom(errorMessage);
    }

    return _tokensWithFetchedUser(response);
  }

  Future<String> sendPhoneCode(
    String phoneNumber,
    String recaptchaToken,
  ) async {
    final response = await _postToIdentity('accounts:sendVerificationCode', {
      'phoneNumber': phoneNumber,
      'recaptchaToken': recaptchaToken,
    });

    return _toText(response['sessionInfo']);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _postToIdentity('accounts:sendOobCode', {
      'requestType': 'PASSWORD_RESET',
      'email': email,
    });
  }

  Future<void> confirmPasswordReset(String code, String newPassword) async {
    await _postToIdentity('accounts:resetPassword', {
      'oobCode': code,
      'newPassword': newPassword,
    });
  }

  Future<void> sendVerificationEmail(String accessToken) async {
    await _postToIdentity('accounts:sendOobCode', {
      'requestType': 'VERIFY_EMAIL',
      'idToken': accessToken,
    });
  }

  Future<void> deleteAccount(String accessToken) async {
    await _postToIdentity('accounts:delete', {'idToken': accessToken});
  }

  /// Firebase answers with new tokens, which replace the old ones.
  Future<AuthTokensEntity> changeDisplayName(
    String accessToken,
    String displayName,
  ) async {
    final response = await _postToIdentity('accounts:update', {
      'idToken': accessToken,
      'displayName': displayName,
      'returnSecureToken': true,
    });

    return _tokensWithFetchedUser(response);
  }

  /// Firebase ends the account's other sessions and answers with new tokens
  /// for this one.
  Future<AuthTokensEntity> changePassword(
    String accessToken,
    String newPassword,
  ) async {
    final response = await _postToIdentity('accounts:update', {
      'idToken': accessToken,
      'password': newPassword,
      'returnSecureToken': true,
    });

    return _tokensWithFetchedUser(response);
  }

  Future<void> confirmEmail(String code) async {
    await _postToIdentity('accounts:update', {'oobCode': code});
  }

  Future<AuthUserEntity> fetchUser(String accessToken) async {
    final response = await _postToIdentity('accounts:lookup', {
      'idToken': accessToken,
    });

    final users = response['users'];
    final user = users is List && users.isNotEmpty ? users.first : null;

    if (user is! Map<String, dynamic>) {
      throw _failureFrom('USER_NOT_FOUND');
    }

    final email = _toText(user['email']);
    final phoneNumber = _toText(user['phoneNumber']);
    final linkedProviders = user['providerUserInfo'];
    final hasLinkedProvider =
        linkedProviders is List && linkedProviders.isNotEmpty;
    final isCustomTokenUser = user['customAuth'] == true;
    final isIdentified =
        email.isNotEmpty ||
        phoneNumber.isNotEmpty ||
        hasLinkedProvider ||
        isCustomTokenUser;

    return AuthUserEntity(
      id: _readId(user),
      email: email,
      phoneNumber: phoneNumber,
      displayName: _toText(user['displayName']),
      photoUrl: _toText(user['photoUrl']),
      isEmailVerified: user['emailVerified'] == true,
      isGuest: !isIdentified,
    );
  }

  Future<AuthTokensEntity> refresh(AuthTokensEntity tokens) async {
    final response = await _postTo(
      settings.tokenUrl,
      {'grant_type': 'refresh_token', 'refresh_token': tokens.refreshToken},
      contentType: Headers.formUrlEncodedContentType,
    );

    return AuthTokensEntity(
      user: tokens.user,
      accessToken: _toText(response['id_token']),
      refreshToken: _toText(response['refresh_token']),
      expiresAt: _toExpiration(response['expires_in']),
    );
  }

  Future<AuthTokensEntity> _tokensWithFetchedUser(
    Map<String, dynamic> response,
  ) async {
    final user = await fetchUser(_toText(response['idToken']));

    return _tokensFrom(response, user);
  }

  AuthTokensEntity _tokensFrom(
    Map<String, dynamic> response,
    AuthUserEntity user,
  ) {
    return AuthTokensEntity(
      user: user,
      accessToken: _toText(response['idToken']),
      refreshToken: _toText(response['refreshToken']),
      expiresAt: _toExpiration(response['expiresIn']),
    );
  }

  DateTime _toExpiration(Object? seconds) {
    final lifetime = Duration(seconds: int.tryParse('$seconds') ?? 3600);

    return clock().add(lifetime);
  }

  String _readId(Map<String, dynamic> json) => _toText(json['localId']);

  String _toText(Object? jsonField) => jsonField is String ? jsonField : '';

  Future<Map<String, dynamic>> _postToIdentity(
    String method,
    Map<String, Object?> body,
  ) {
    return _postTo(
      '${settings.identityUrl}/$method',
      body,
      contentType: Headers.jsonContentType,
    );
  }

  Future<Map<String, dynamic>> _postTo(
    String url,
    Map<String, Object?> body, {
    required String contentType,
  }) async {
    final language = languageCode?.call() ?? '';
    final Response<dynamic> response;

    try {
      response = await dio.post<dynamic>(
        url,
        queryParameters: {'key': settings.apiKey},
        data: body,
        options: Options(
          validateStatus: (_) => true,
          contentType: contentType,
          headers: {
            if (language.isNotEmpty) 'X-Firebase-Locale': language,
          },
        ),
      );
    } on DioException catch (e, s) {
      throw AuthFailure(
        AuthFailureReasonEnum.serverUnavailable,
        s,
        detail: settings.isDebugMode
            ? 'POST $url: ${e.type.name} ${e.message ?? ''} ${e.error ?? ''}'
            : e.message ?? e.type.name,
      );
    }

    final responseBody = response.data;
    final status = response.statusCode ?? 0;
    final isSuccessful = status >= 200 && status < 300;

    if (isSuccessful && responseBody is Map<String, dynamic>) {
      return responseBody;
    }

    final answer = settings.isDebugMode
        ? '\nPOST $url -> HTTP $status\n$responseBody'
        : '';

    if (status >= 500) {
      throw AuthFailure(
        AuthFailureReasonEnum.serverUnavailable,
        StackTrace.current,
        detail: 'HTTP $status$answer',
      );
    }

    final error = responseBody is Map ? responseBody['error'] : null;
    final message = error is Map ? _toText(error['message']) : '';

    throw _failureFrom(message.isEmpty ? 'HTTP $status' : message, answer);
  }

  /// Messages come as 'WEAK_PASSWORD : Password should be at least...'.
  AuthFailure _failureFrom(String message, [String answer = '']) {
    final code = message.split(RegExp(r'[\s:]')).first;

    return AuthFailure(
      firebaseFailureReasons[code] ?? AuthFailureReasonEnum.unknown,
      StackTrace.current,
      detail: '$message$answer',
    );
  }
}
