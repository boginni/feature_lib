import '../entities/provider_credential_entity.dart';

abstract interface class ProviderCredentialDatasource {
  Future<ProviderCredentialEntity> requestCredential();
}
