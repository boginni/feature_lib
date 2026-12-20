import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_auth_datasource.dart';

class FlutterFirePasswordChangeAuthRepository
    implements PasswordChangeAuthRepository {
  const FlutterFirePasswordChangeAuthRepository(this.datasource);

  final FlutterFireAuthDatasource datasource;

  @override
  Future<Result<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await datasource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
