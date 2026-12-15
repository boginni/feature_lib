import 'package:error_handler_with_result/error_handler_with_result.dart';

/// Deletes the signed-in account for good and ends the session. Firebase and
/// most servers refuse it some time after sign-in: the failure is then
/// `recentSignInRequired`.
abstract interface class AccountDeletionAuthRepository {
  Future<Result<void>> deleteAccount();
}
