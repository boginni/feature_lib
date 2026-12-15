import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_email_password_datasource.dart';

class CustomEmailPasswordAuthRepository implements EmailPasswordAuthRepository {
  const CustomEmailPasswordAuthRepository(this.datasource, this.session);

  final CustomEmailPasswordDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<AuthUserEntity>> signIn(String email, String password) async {
    try {
      final tokens = await datasource.signIn(email, password);

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthUserEntity>> signUp(String email, String password) async {
    try {
      final tokens = await datasource.signUp(email, password);

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
