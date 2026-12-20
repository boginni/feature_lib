import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_password_change_datasource.dart';

class CustomPasswordChangeAuthRepository
    implements PasswordChangeAuthRepository {
  const CustomPasswordChangeAuthRepository(this.datasource, this.session);

  final CustomPasswordChangeDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final tokens = await session.requireValidTokens();
      final changedTokens = await datasource.changePassword(
        tokens,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      await session.save(changedTokens);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
