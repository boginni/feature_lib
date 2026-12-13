import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_password_recovery_datasource.dart';

class CustomPasswordRecoveryAuthRepository
    implements PasswordRecoveryAuthRepository {
  const CustomPasswordRecoveryAuthRepository(this.datasource);

  final CustomPasswordRecoveryDatasource datasource;

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await datasource.sendPasswordResetEmail(email);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> confirmPasswordReset(
    String code,
    String newPassword,
  ) async {
    try {
      await datasource.confirmPasswordReset(code, newPassword);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
