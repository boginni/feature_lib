import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/contracts/provider_credential_datasource.dart';
import 'firebase_auth_datasource.dart';
import 'firebase_provider_id_extension.dart';

class FirebaseProviderAuthRepository implements ProviderAuthRepository {
  const FirebaseProviderAuthRepository(
    this.datasource,
    this.session, {
    required this.credentialDatasources,
  });

  final FirebaseAuthDatasource datasource;
  final AuthSessionStore session;
  final Map<AuthProviderEnum, ProviderCredentialDatasource>
  credentialDatasources;

  @override
  List<AuthProviderEnum> get providers => credentialDatasources.keys.toList();

  @override
  Future<Result<AuthUserEntity>> signInWithProvider(
    AuthProviderEnum provider,
  ) async {
    try {
      final credentialDatasource = credentialDatasources[provider];

      if (credentialDatasource == null) {
        throw AuthFailure(
          AuthFailureReasonEnum.methodNotEnabled,
          StackTrace.current,
          detail: provider.name,
        );
      }

      final credential = await credentialDatasource.requestCredential();
      final tokens = await datasource.signInWithProvider(
        provider.firebaseId,
        credential,
      );

      return Result.success(await session.save(tokens));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
