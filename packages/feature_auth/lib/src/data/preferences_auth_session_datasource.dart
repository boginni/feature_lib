import 'package:shared_preferences/shared_preferences.dart';

import '../domain/contracts/auth_session_datasource.dart';

class PreferencesAuthSessionDatasource implements AuthSessionDatasource {
  const PreferencesAuthSessionDatasource(
    this.preferences, {
    this.storageKey = 'feature_auth_session',
  });

  final SharedPreferencesAsync preferences;
  final String storageKey;

  @override
  Future<String?> read() => preferences.getString(storageKey);

  @override
  Future<void> write(String session) =>
      preferences.setString(storageKey, session);

  @override
  Future<void> delete() => preferences.remove(storageKey);
}
