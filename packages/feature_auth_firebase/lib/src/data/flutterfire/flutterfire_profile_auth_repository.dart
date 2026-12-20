import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import 'flutterfire_auth_datasource.dart';

class FlutterFireProfileAuthRepository implements ProfileAuthRepository {
  const FlutterFireProfileAuthRepository(this.datasource);

  final FlutterFireAuthDatasource datasource;

  @override
  Future<Result<AuthUserEntity>> changeDisplayName(String displayName) async {
    try {
      return Result.success(await datasource.changeDisplayName(displayName));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
