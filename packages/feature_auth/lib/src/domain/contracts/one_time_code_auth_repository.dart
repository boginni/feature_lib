import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/auth_user_entity.dart';
import '../entities/one_time_code_challenge_entity.dart';
import '../entities/one_time_code_channel_enum.dart';

abstract interface class OneTimeCodeAuthRepository {
  OneTimeCodeChannelEnum get channel;

  Future<Result<OneTimeCodeChallengeEntity>> requestCode(String destination);

  Future<Result<AuthUserEntity>> verifyCode(String challengeId, String code);
}
