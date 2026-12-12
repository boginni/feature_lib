import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_email_verification_backend.dart';

class CustomEmailVerificationAuth implements EmailVerificationAuth {
  const CustomEmailVerificationAuth(this.backend, this.session);

  final CustomEmailVerificationBackend backend;
  final StoredAuthSession session;

  @override
  Future<Result<void>> sendVerificationEmail() async {
    try {
      await backend.sendVerificationEmail(await session.requireValidTokens());

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> confirmEmail(String code) async {
    try {
      await backend.confirmEmail(code);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
