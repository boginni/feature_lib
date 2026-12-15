import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_phone_datasource.dart';

class FlutterFirePhoneCodeAuthRepository implements OneTimeCodeAuthRepository {
  const FlutterFirePhoneCodeAuthRepository(this.phoneDatasource);

  final FlutterFirePhoneDatasource phoneDatasource;

  @override
  OneTimeCodeChannelEnum get channel => OneTimeCodeChannelEnum.phone;

  @override
  Future<Result<OneTimeCodeChallengeEntity>> requestCode(
    String destination,
  ) async {
    try {
      final verificationId = await phoneDatasource.sendCode(destination);

      return Result.success(
        OneTimeCodeChallengeEntity(
          id: verificationId,
          destination: destination,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthUserEntity>> verifyCode(
    String challengeId,
    String code,
  ) async {
    try {
      return Result.success(
        await phoneDatasource.signInWithCode(challengeId, code),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
