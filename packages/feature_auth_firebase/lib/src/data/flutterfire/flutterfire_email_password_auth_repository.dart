import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_auth_datasource.dart';

class FlutterFireEmailPasswordAuthRepository
    implements EmailPasswordAuthRepository {
  const FlutterFireEmailPasswordAuthRepository(this.datasource);

  final FlutterFireAuthDatasource datasource;

  @override
  Future<Result<AuthUserEntity>> signIn(String email, String password) async {
    try {
      return Result.success(await datasource.signIn(email, password));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthUserEntity>> signUp(String email, String password) async {
    try {
      return Result.success(await datasource.signUp(email, password));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
