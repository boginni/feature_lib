import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebaseGuestAuth implements GuestAuth {
  const FirebaseGuestAuth(this.datasource, this.session);

  final FirebaseAuthDatasource datasource;
  final StoredAuthSession session;

  @override
  Future<Result<AuthUserEntity>> continueAsGuest() async {
    try {
      final tokens = await datasource.signUpAsGuest();

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthUserEntity>> upgradeGuest(
    String email,
    String password,
  ) async {
    try {
      final guestTokens = await session.requireValidTokens();
      final tokens = await datasource.linkEmailPassword(
        guestTokens.accessToken,
        email,
        password,
      );

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
