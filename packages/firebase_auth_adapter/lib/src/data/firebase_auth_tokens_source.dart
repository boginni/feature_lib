import 'package:feature_auth/feature_auth.dart';

import 'firebase_auth_datasource.dart';

class FirebaseAuthTokensSource implements AuthTokensSource {
  const FirebaseAuthTokensSource(this.datasource);

  final FirebaseAuthDatasource datasource;

  @override
  Future<AuthTokensEntity> refresh(AuthTokensEntity tokens) =>
      datasource.refresh(tokens);

  @override
  Future<AuthUserEntity> fetchUser(AuthTokensEntity tokens) =>
      datasource.fetchUser(tokens.accessToken);

  // Firebase has no client call to revoke a session: signing out only forgets
  // the tokens, as its own SDKs do.
  @override
  Future<void> revoke(AuthTokensEntity tokens) async {}
}
