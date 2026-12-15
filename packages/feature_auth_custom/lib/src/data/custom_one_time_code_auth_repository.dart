import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_one_time_code_datasource.dart';

class CustomOneTimeCodeAuthRepository implements OneTimeCodeAuthRepository {
  const CustomOneTimeCodeAuthRepository(this.datasource, this.session);

  final CustomOneTimeCodeDatasource datasource;
  final AuthSessionStore session;

  @override
  OneTimeCodeChannelEnum get channel => datasource.channel;

  @override
  Future<Result<OneTimeCodeChallengeEntity>> requestCode(
    String destination,
  ) async {
    try {
      final challengeId = await datasource.requestChallengeId(destination);

      return Result.success(
        OneTimeCodeChallengeEntity(id: challengeId, destination: destination),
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
      final tokens = await datasource.verifyCode(challengeId, code);

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
