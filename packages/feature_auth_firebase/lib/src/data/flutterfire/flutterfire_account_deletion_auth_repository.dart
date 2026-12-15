import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_auth_datasource.dart';

class FlutterFireAccountDeletionAuthRepository
    implements AccountDeletionAuthRepository {
  const FlutterFireAccountDeletionAuthRepository(this.datasource);

  final FlutterFireAuthDatasource datasource;

  @override
  Future<Result<void>> deleteAccount() async {
    try {
      await datasource.deleteAccount();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
