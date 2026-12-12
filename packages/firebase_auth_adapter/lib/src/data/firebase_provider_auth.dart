import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../domain/contracts/provider_credential_source.dart';
import 'firebase_auth_datasource.dart';

class FirebaseProviderAuth implements ProviderAuth {
  const FirebaseProviderAuth(
    this.datasource,
    this.session, {
    required this.credentialSources,
  });

  final FirebaseAuthDatasource datasource;
  final StoredAuthSession session;
  final Map<AuthProviderEnum, ProviderCredentialSource> credentialSources;

  @override
  List<AuthProviderEnum> get providers => credentialSources.keys.toList();

  @override
  Future<Result<AuthUserEntity>> signInWithProvider(
    AuthProviderEnum provider,
  ) async {
    try {
      final source = credentialSources[provider];

      if (source == null) {
        throw AuthFailure(
          AuthFailureReasonEnum.methodNotEnabled,
          StackTrace.current,
          detail: provider.name,
        );
      }

      final credential = await source.requestCredential();
      final tokens = await datasource.signInWithProvider(
        _firebaseId(provider),
        credential,
      );

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  String _firebaseId(AuthProviderEnum provider) {
    return switch (provider) {
      AuthProviderEnum.google => 'google.com',
      AuthProviderEnum.apple => 'apple.com',
      AuthProviderEnum.facebook => 'facebook.com',
      AuthProviderEnum.github => 'github.com',
      AuthProviderEnum.microsoft => 'microsoft.com',
    };
  }
}
