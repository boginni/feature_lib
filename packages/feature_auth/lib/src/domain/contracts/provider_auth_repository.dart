import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/auth_provider_enum.dart';
import '../entities/auth_user_entity.dart';

abstract interface class ProviderAuthRepository {
  List<AuthProviderEnum> get providers;

  Future<Result<AuthUserEntity>> signInWithProvider(AuthProviderEnum provider);
}
