import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_auth_datasource.dart';

class FlutterFireGuestAuthRepository implements GuestAuthRepository {
  const FlutterFireGuestAuthRepository(this.datasource);

  final FlutterFireAuthDatasource datasource;

  @override
  Future<Result<AuthUserEntity>> continueAsGuest() async {
    try {
      return Result.success(await datasource.signInAsGuest());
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
      return Result.success(
        await datasource.linkEmailPassword(email, password),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
