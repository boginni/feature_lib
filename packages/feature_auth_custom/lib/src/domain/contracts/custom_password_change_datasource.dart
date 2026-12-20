import 'package:feature_auth/feature_auth.dart';

/// Checks `currentPassword` itself, failing with `invalidCredentials`, and
/// answers with the tokens the session keeps afterwards.
abstract interface class CustomPasswordChangeDatasource {
  Future<AuthTokensEntity> changePassword(
    AuthTokensEntity tokens, {
    required String currentPassword,
    required String newPassword,
  });
}
