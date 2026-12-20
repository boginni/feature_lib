import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/auth_user_entity.dart';

/// Changes what the signed-in user's profile shows. `watchUser` sends the
/// changed user too.
abstract interface class ProfileAuthRepository {
  Future<Result<AuthUserEntity>> changeDisplayName(String displayName);
}
