import 'package:feature_auth/feature_auth.dart';

abstract interface class OneTimeCodeServer {
  OneTimeCodeChannelEnum get channel;

  Future<String> requestChallengeId(String destination);

  Future<String> exchangeCodeForCustomToken(String challengeId, String code);
}
