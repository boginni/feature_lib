class FirebaseAuthSettingsEntity {
  const FirebaseAuthSettingsEntity({
    required this.apiKey,
    this.emulatorHost = '',
  });

  final String apiKey;
  final String emulatorHost;

  bool get usesEmulator => emulatorHost.isNotEmpty;

  String get identityUrl => usesEmulator
      ? 'http://$emulatorHost/identitytoolkit.googleapis.com/v1'
      : 'https://identitytoolkit.googleapis.com/v1';

  String get tokenUrl => usesEmulator
      ? 'http://$emulatorHost/securetoken.googleapis.com/v1/token'
      : 'https://securetoken.googleapis.com/v1/token';
}
