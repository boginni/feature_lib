import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_one_time_code_backend.dart';

class CustomOneTimeCodeAuth implements OneTimeCodeAuth {
  const CustomOneTimeCodeAuth(this.backend, this.session);

  final CustomOneTimeCodeBackend backend;
  final StoredAuthSession session;

  @override
  OneTimeCodeChannelEnum get channel => backend.channel;

  @override
  Future<Result<OneTimeCodeChallengeEntity>> requestCode(
    String destination,
  ) async {
    try {
      final challengeId = await backend.requestChallengeId(destination);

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
      final tokens = await backend.verifyCode(challengeId, code);

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
