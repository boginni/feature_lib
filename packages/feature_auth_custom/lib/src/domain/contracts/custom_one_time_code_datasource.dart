import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomOneTimeCodeDatasource {
  OneTimeCodeChannelEnum get channel;

  Future<String> requestChallengeId(String destination);

  Future<AuthTokensEntity> verifyCode(String challengeId, String code);
}
