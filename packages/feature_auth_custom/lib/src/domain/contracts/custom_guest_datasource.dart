import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomGuestDatasource {
  Future<AuthTokensEntity> createGuest();

  Future<AuthTokensEntity> upgradeGuest(
    AuthTokensEntity guestTokens,
    String email,
    String password,
  );
}
