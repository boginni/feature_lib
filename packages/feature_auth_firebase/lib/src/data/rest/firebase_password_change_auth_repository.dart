import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebasePasswordChangeAuthRepository
    implements PasswordChangeAuthRepository {
  const FirebasePasswordChangeAuthRepository(this.datasource, this.session);

  final FirebaseAuthDatasource datasource;
  final AuthSessionStore session;

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final tokens = await session.requireValidTokens();
      final freshTokens = await datasource.signInWithPassword(
        tokens.user.email,
        currentPassword,
      );
      final changedTokens = await datasource.changePassword(
        freshTokens.accessToken,
        newPassword,
      );

      await session.save(changedTokens);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
