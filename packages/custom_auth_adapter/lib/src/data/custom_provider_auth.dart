import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_provider_backend.dart';

class CustomProviderAuth implements ProviderAuth {
  const CustomProviderAuth(this.backend, this.session);

  final CustomProviderBackend backend;
  final StoredAuthSession session;

  @override
  List<AuthProviderEnum> get providers => backend.providers;

  @override
  Future<Result<AuthUserEntity>> signInWithProvider(
    AuthProviderEnum provider,
  ) async {
    try {
      final tokens = await backend.signInWithProvider(provider);

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
