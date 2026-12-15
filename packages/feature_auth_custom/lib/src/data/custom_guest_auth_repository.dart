import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_guest_datasource.dart';

class CustomGuestAuthRepository implements GuestAuthRepository {
  const CustomGuestAuthRepository(this.datasource, this.session);

  final CustomGuestDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<AuthUserEntity>> continueAsGuest() async {
    try {
      final tokens = await datasource.createGuest();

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
      final tokens = await datasource.upgradeGuest(
        guestTokens,
        email,
        password,
      );

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
