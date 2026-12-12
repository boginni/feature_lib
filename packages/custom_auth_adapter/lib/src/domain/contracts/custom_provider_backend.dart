import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomProviderBackend {
  List<AuthProviderEnum> get providers;

  Future<AuthTokensEntity> signInWithProvider(AuthProviderEnum provider);
}
