import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class PasswordRecoveryAuthRepository {
  Future<Result<void>> sendPasswordResetEmail(String email);

  Future<Result<void>> confirmPasswordReset(String code, String newPassword);
}
