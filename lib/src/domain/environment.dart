final class Environment {
  const Environment._();

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://url-shortener-server.onrender.com/api',
  );

  static const bool isProduction = bool.fromEnvironment('IS_PRODUCTION');

  static const String faviconProxy = String.fromEnvironment(
    'FAVICON_PROXY',
    defaultValue: 'https://www.google.com/s2/favicons',
  );

  static const String initialPath = String.fromEnvironment('INITIAL_PATH');

  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
  );

  static const String authEmulatorHost = String.fromEnvironment(
    'AUTH_EMULATOR_HOST',
  );

  static const bool usesSandboxAuth = bool.fromEnvironment(
    'USES_SANDBOX_AUTH',
  );

  static String get ciCommitBranch => '';

  static String get ciCommitShortSha => '';

  static String get ciBuildDate => '';
}
