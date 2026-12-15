import 'package:feature_auth/feature_auth.dart';

abstract interface class CustomAccountDeletionDatasource {
  Future<void> deleteAccount(AuthTokensEntity tokens);
}
