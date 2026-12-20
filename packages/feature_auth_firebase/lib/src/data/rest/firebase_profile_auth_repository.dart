import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebaseProfileAuthRepository implements ProfileAuthRepository {
  const FirebaseProfileAuthRepository(this.datasource, this.session);

  final FirebaseAuthDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<AuthUserEntity>> changeDisplayName(String displayName) async {
    try {
      final tokens = await session.requireValidTokens();
      final changedTokens = await datasource.changeDisplayName(
        tokens.accessToken,
        displayName,
      );

      return Result.success(await session.save(changedTokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
