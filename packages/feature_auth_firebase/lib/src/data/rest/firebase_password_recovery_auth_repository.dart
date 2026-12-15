import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebasePasswordRecoveryAuthRepository
    implements PasswordRecoveryAuthRepository {
  const FirebasePasswordRecoveryAuthRepository(this.datasource);

  final FirebaseAuthDatasource datasource;

  /// An unknown email answers like a known one, so the page can't be used to
  /// find out who has an account. Projects with email enumeration protection
  /// already get this from Firebase.
  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await datasource.sendPasswordResetEmail(email);

      return const Result.success();
    } on AuthFailure catch (failure) {
      final isUnknownEmail =
          failure.reason == AuthFailureReasonEnum.invalidCredentials;

      return isUnknownEmail ? const Result.success() : Result.failure(failure);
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
