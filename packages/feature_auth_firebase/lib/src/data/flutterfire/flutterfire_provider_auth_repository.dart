import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';

import '../../domain/contracts/provider_credential_datasource.dart';
import 'flutterfire_auth_datasource.dart';

/// A provider with a credential datasource signs in with its token, on any
/// platform. The others run `firebase_auth`'s own flow: a popup on the web,
/// the system's sign-in on Android and iOS.
class FlutterFireProviderAuthRepository implements ProviderAuthRepository {
  const FlutterFireProviderAuthRepository(
    this.datasource, {
    required this.credentialDatasources,
    required this.providersSignedInByFirebase,
  });

  final FlutterFireAuthDatasource datasource;
  final Map<AuthProviderEnum, ProviderCredentialDatasource>
  credentialDatasources;
  final List<AuthProviderEnum> providersSignedInByFirebase;

  @override
  List<AuthProviderEnum> get providers => {
    ...credentialDatasources.keys,
    ...providersSignedInByFirebase,
  }.toList();

  @override
  Future<Result<AuthUserEntity>> signInWithProvider(
    AuthProviderEnum provider,
  ) async {
    try {
      final credentialDatasource = credentialDatasources[provider];

      if (credentialDatasource != null) {
        final credential = await credentialDatasource.requestCredential();

        return Result.success(
          await datasource.signInWithProviderCredential(provider, credential),
        );
      }

      final isSignedInByFirebase = providersSignedInByFirebase.contains(
        provider,
      );

      if (isSignedInByFirebase == false) {
        throw AuthFailure(
          AuthFailureReasonEnum.methodNotEnabled,
          StackTrace.current,
          detail: provider.name,
        );
      }

      return Result.success(await datasource.signInWithFirebaseFlow(provider));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
