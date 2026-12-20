import 'package:feature_auth/feature_auth.dart';

/// Answers with the session's tokens holding the changed user; new tokens if
/// the server rotates them.
abstract interface class CustomProfileDatasource {
  Future<AuthTokensEntity> changeDisplayName(
    AuthTokensEntity tokens,
    String displayName,
  );
}
