import 'package:error_handler_with_result/error_handler_with_result.dart';

/// Changes the signed-in user's password inside the app. Asking for the
/// current one signs the user in again first, so the change isn't refused as
/// `recentSignInRequired`; a wrong one fails as `invalidCredentials`.
abstract interface class PasswordChangeAuthRepository {
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
