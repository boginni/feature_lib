import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/auth_user_entity.dart';

abstract interface class EmailPasswordAuthRepository {
  Future<Result<AuthUserEntity>> signIn(String email, String password);

  Future<Result<AuthUserEntity>> signUp(String email, String password);
}
