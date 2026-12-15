import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomEmailVerificationDatasource {
  Future<void> sendVerificationEmail(AuthTokensEntity tokens);

  Future<void> confirmEmail(String code);
}
