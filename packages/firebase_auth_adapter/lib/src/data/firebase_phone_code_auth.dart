import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/phone_verification_token_source.dart';
import 'firebase_auth_datasource.dart';

class FirebasePhoneCodeAuth implements OneTimeCodeAuth {
  const FirebasePhoneCodeAuth(this.datasource, this.session, this.tokenSource);

  final FirebaseAuthDatasource datasource;
  final StoredAuthSession session;
  final PhoneVerificationTokenSource tokenSource;

  @override
  OneTimeCodeChannelEnum get channel => OneTimeCodeChannelEnum.phone;

  @override
  Future<Result<OneTimeCodeChallengeEntity>> requestCode(
    String destination,
  ) async {
    try {
      final recaptchaToken = await tokenSource.requestRecaptchaToken(
        destination,
      );
      final sessionInfo = await datasource.sendPhoneCode(
        destination,
        recaptchaToken,
      );

      return Result.success(
        OneTimeCodeChallengeEntity(id: sessionInfo, destination: destination),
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
      final tokens = await datasource.signInWithPhoneNumber(
        challengeId,
        code,
      );

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
