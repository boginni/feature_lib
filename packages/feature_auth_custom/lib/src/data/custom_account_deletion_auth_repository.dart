import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_account_deletion_datasource.dart';

class CustomAccountDeletionAuthRepository
    implements AccountDeletionAuthRepository {
  const CustomAccountDeletionAuthRepository(this.datasource, this.session);

  final CustomAccountDeletionDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      final tokens = await session.requireValidTokens();

      await datasource.deleteAccount(tokens);
      await session.forgetTokens();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
