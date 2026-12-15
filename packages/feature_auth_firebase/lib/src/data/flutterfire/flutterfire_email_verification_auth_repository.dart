import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_auth_datasource.dart';

class FlutterFireEmailVerificationAuthRepository
    implements EmailVerificationAuthRepository {
  const FlutterFireEmailVerificationAuthRepository(this.datasource);

  final FlutterFireAuthDatasource datasource;

  @override
  Future<Result<void>> sendVerificationEmail() async {
    try {
      await datasource.sendVerificationEmail();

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
