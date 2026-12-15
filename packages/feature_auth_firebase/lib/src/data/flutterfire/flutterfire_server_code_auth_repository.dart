import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/contracts/one_time_code_datasource.dart';
import 'flutterfire_auth_datasource.dart';

class FlutterFireServerCodeAuthRepository implements OneTimeCodeAuthRepository {
  const FlutterFireServerCodeAuthRepository(this.datasource, this.server);

  final FlutterFireAuthDatasource datasource;
  final OneTimeCodeDatasource server;

  @override
  OneTimeCodeChannelEnum get channel => server.channel;

  @override
  Future<Result<OneTimeCodeChallengeEntity>> requestCode(
    String destination,
  ) async {
    try {
      final challengeId = await server.requestChallengeId(destination);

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
      final customToken = await server.exchangeCodeForCustomToken(
        challengeId,
        code,
      );

      return Result.success(
        await datasource.signInWithCustomToken(customToken),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
