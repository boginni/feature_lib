import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebaseAccountDeletionAuthRepository
    implements AccountDeletionAuthRepository {
  const FirebaseAccountDeletionAuthRepository(this.datasource, this.session);

  final FirebaseAuthDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      final tokens = await session.requireValidTokens();

      await datasource.deleteAccount(tokens.accessToken);
      await session.forgetTokens();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
