import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/auth_user_entity.dart';

abstract interface class GuestAuthRepository {
  Future<Result<AuthUserEntity>> continueAsGuest();

  Future<Result<AuthUserEntity>> upgradeGuest(String email, String password);
}
