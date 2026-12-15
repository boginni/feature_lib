import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebaseEmailVerificationAuthRepository
    implements EmailVerificationAuthRepository {
  const FirebaseEmailVerificationAuthRepository(this.datasource, this.session);

  final FirebaseAuthDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<void>> sendVerificationEmail() async {
    try {
      final tokens = await session.requireValidTokens();

      await datasource.sendVerificationEmail(tokens.accessToken);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> confirmEmail(String code) async {
    try {
      await datasource.confirmEmail(code);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
