import 'package:feature_auth/feature_auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/provider_credential_entity.dart';

class FlutterFireProviderFormat {
  const FlutterFireProviderFormat();

  AuthProvider toProvider(AuthProviderEnum provider) {
    return switch (provider) {
      AuthProviderEnum.google => GoogleAuthProvider(),
      AuthProviderEnum.apple => AppleAuthProvider(),
      AuthProviderEnum.facebook => FacebookAuthProvider(),
      AuthProviderEnum.github => GithubAuthProvider(),
      AuthProviderEnum.microsoft => MicrosoftAuthProvider(),
    };
  }

  AuthCredential toCredential(
    AuthProviderEnum provider,
    ProviderCredentialEntity credential,
  ) {
    final idToken = credential.idToken.isEmpty ? null : credential.idToken;
    final accessToken = credential.accessToken.isEmpty
        ? null
        : credential.accessToken;
    final rawNonce = credential.nonce.isEmpty ? null : credential.nonce;

    return switch (provider) {
      AuthProviderEnum.google => GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      ),
      AuthProviderEnum.facebook => FacebookAuthProvider.credential(
        credential.accessToken,
      ),
      AuthProviderEnum.github => GithubAuthProvider.credential(
        credential.accessToken,
      ),
      AuthProviderEnum.apple => OAuthProvider('apple.com').credential(
        idToken: idToken,
        accessToken: accessToken,
        rawNonce: rawNonce,
      ),
      AuthProviderEnum.microsoft => OAuthProvider('microsoft.com').credential(
        idToken: idToken,
        accessToken: accessToken,
      ),
    };
  }
}
