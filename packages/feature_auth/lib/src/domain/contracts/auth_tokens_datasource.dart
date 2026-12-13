import '../entities/auth_tokens_entity.dart';
import '../entities/auth_user_entity.dart';

abstract interface class AuthTokensDatasource {
  Future<AuthTokensEntity> refresh(AuthTokensEntity tokens);

  Future<AuthUserEntity> fetchUser(AuthTokensEntity tokens);

  Future<void> revoke(AuthTokensEntity tokens);
}
