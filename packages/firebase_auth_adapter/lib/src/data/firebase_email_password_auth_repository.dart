import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebaseEmailPasswordAuthRepository
    implements EmailPasswordAuthRepository {
  const FirebaseEmailPasswordAuthRepository(this.datasource, this.session);

  final FirebaseAuthDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<AuthUserEntity>> signIn(String email, String password) async {
    try {
      final tokens = await datasource.signInWithPassword(email, password);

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
