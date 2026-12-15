class FirebaseAuthSettingsEntity {
  const FirebaseAuthSettingsEntity({
    required this.apiKey,
    this.emulatorHost = '',
    this.isDebugMode = false,
  });

  final String apiKey;
  final String emulatorHost;

  /// Failures carry the call, the HTTP status and Firebase's whole answer, and the auth screens show them
  /// (`AuthAdapter.isDebugMode`). For setting a project up; keep it off in releases.
  final bool isDebugMode;

  bool get usesEmulator => emulatorHost.isNotEmpty;

  String get identityUrl => usesEmulator
      ? 'http://$emulatorHost/identitytoolkit.googleapis.com/v1'
      : 'https://identitytoolkit.googleapis.com/v1';

  String get tokenUrl => usesEmulator
      ? 'http://$emulatorHost/securetoken.googleapis.com/v1/token'
      : 'https://securetoken.googleapis.com/v1/token';
}
