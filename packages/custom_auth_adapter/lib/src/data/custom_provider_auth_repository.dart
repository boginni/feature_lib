import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_provider_datasource.dart';

class CustomProviderAuthRepository implements ProviderAuthRepository {
  const CustomProviderAuthRepository(this.datasource, this.session);

  final CustomProviderDatasource datasource;
  final AuthSessionStore session;

  @override
  List<AuthProviderEnum> get providers => datasource.providers;

  @override
  Future<Result<AuthUserEntity>> signInWithProvider(
    AuthProviderEnum provider,
  ) async {
    try {
      final tokens = await datasource.signInWithProvider(provider);

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
