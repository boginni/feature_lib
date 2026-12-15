import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/contracts/phone_verification_token_datasource.dart';
import 'firebase_auth_datasource.dart';

class FirebasePhoneCodeAuthRepository implements OneTimeCodeAuthRepository {
  const FirebasePhoneCodeAuthRepository(
    this.datasource,
    this.session,
    this.tokenDatasource,
  );

  final FirebaseAuthDatasource datasource;
  final AuthSessionStore session;
  final PhoneVerificationTokenDatasource tokenDatasource;

  @override
  OneTimeCodeChannelEnum get channel => OneTimeCodeChannelEnum.phone;

  @override
  Future<Result<OneTimeCodeChallengeEntity>> requestCode(
    String destination,
  ) async {
    try {
      final recaptchaToken = await tokenDatasource.requestRecaptchaToken(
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
