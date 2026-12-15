import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomProviderDatasource {
  List<AuthProviderEnum> get providers;

  Future<AuthTokensEntity> signInWithProvider(AuthProviderEnum provider);
}
