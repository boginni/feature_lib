import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/custom_profile_datasource.dart';

class CustomProfileAuthRepository implements ProfileAuthRepository {
  const CustomProfileAuthRepository(this.datasource, this.session);

  final CustomProfileDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<AuthUserEntity>> changeDisplayName(String displayName) async {
    try {
      final tokens = await session.requireValidTokens();
      final changedTokens = await datasource.changeDisplayName(
        tokens,
        displayName,
      );

      return Result.success(await session.save(changedTokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
