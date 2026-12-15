import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_auth_datasource.dart';

class FlutterFireSessionAuthRepository implements AuthSessionRepository {
  const FlutterFireSessionAuthRepository(this.datasource);

  final FlutterFireAuthDatasource datasource;

  @override
  Stream<AuthUserEntity?> watchUser() => datasource.watchUser();

  @override
  Future<Result<AuthUserEntity?>> currentUser() async {
    try {
      return Result.success(datasource.currentUser());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthUserEntity?>> reloadUser() async {
    try {
      return Result.success(await datasource.reloadUser());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<String?>> accessToken() async {
    try {
      return Result.success(await datasource.idToken());
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await datasource.signOut();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
