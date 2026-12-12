import 'auth_user_entity.dart';

class AuthTokensEntity {
  const AuthTokensEntity({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final AuthUserEntity user;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  AuthTokensEntity withUser(AuthUserEntity user) {
    return AuthTokensEntity(
      user: user,
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }
}
