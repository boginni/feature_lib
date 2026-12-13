import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/auth_user_entity.dart';

abstract interface class AuthSessionRepository {
  Stream<AuthUserEntity?> watchUser();

  Future<Result<AuthUserEntity?>> currentUser();

  Future<Result<AuthUserEntity?>> reloadUser();

  Future<Result<String?>> accessToken();

  Future<Result<void>> signOut();
}
