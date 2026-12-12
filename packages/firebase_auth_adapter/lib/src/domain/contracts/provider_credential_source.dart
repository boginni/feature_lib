import '../entities/provider_credential_entity.dart';

abstract interface class ProviderCredentialSource {
  Future<ProviderCredentialEntity> requestCredential();
}
