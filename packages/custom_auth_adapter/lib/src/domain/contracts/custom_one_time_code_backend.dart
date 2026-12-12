import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomOneTimeCodeBackend {
  OneTimeCodeChannelEnum get channel;

  Future<String> requestChallengeId(String destination);

  Future<AuthTokensEntity> verifyCode(String challengeId, String code);
}
