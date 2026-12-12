import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomEmailPasswordBackend {
  Future<AuthTokensEntity> signIn(String email, String password);

  Future<AuthTokensEntity> signUp(String email, String password);
}
