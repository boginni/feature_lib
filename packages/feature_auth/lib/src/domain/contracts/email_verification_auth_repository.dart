import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class EmailVerificationAuthRepository {
  Future<Result<void>> sendVerificationEmail();

  Future<Result<void>> confirmEmail(String code);
}
