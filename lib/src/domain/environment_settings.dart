class EnvironmentSettings {
  const EnvironmentSettings({
    this.baseUrl = const String.fromEnvironment(
      'BASE_URL',
      defaultValue: 'https://url-shortener-server.onrender.com/api',
    ),
    this.isProduction = const bool.fromEnvironment('IS_PRODUCTION'),
    this.faviconProxy = const String.fromEnvironment(
      'FAVICON_PROXY',
      defaultValue: 'https://www.google.com/s2/favicons',
    ),
    this.initialPath = const String.fromEnvironment('INITIAL_PATH'),
    this.firebaseApiKey = const String.fromEnvironment(
      'FIREBASE_API_KEY',
    ),
    this.authEmulatorHost = const String.fromEnvironment(
      'AUTH_EMULATOR_HOST',
    ),
    this.usesSandboxAuth = const bool.fromEnvironment(
      'USES_SANDBOX_AUTH',
    ),
  });

  final String baseUrl;

  final bool isProduction;

  final String faviconProxy;

  final String initialPath;

  final String firebaseApiKey;

  final String authEmulatorHost;

  final bool usesSandboxAuth;
}
