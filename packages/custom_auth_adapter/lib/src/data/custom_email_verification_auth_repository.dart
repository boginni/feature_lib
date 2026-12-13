import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_email_verification_datasource.dart';

class CustomEmailVerificationAuthRepository
    implements EmailVerificationAuthRepository {
  const CustomEmailVerificationAuthRepository(this.datasource, this.session);

  final CustomEmailVerificationDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<void>> sendVerificationEmail() async {
    try {
      await datasource.sendVerificationEmail(
        await session.requireValidTokens(),
      );

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<void>> confirmEmail(String code) async {
    try {
      await datasource.confirmEmail(code);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
