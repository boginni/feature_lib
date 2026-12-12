import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_password_recovery_backend.dart';

class CustomPasswordRecoveryAuth implements PasswordRecoveryAuth {
  const CustomPasswordRecoveryAuth(this.backend);

  final CustomPasswordRecoveryBackend backend;

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await backend.sendPasswordResetEmail(email);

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
      await backend.confirmPasswordReset(code, newPassword);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
