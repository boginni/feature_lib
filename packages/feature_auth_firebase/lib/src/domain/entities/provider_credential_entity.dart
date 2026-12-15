class ProviderCredentialEntity {
  const ProviderCredentialEntity({
    this.idToken = '',
    this.accessToken = '',
    this.nonce = '',
  });

  final String idToken;
  final String accessToken;
  final String nonce;
}
