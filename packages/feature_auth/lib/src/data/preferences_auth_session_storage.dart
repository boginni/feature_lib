import 'package:shared_preferences/shared_preferences.dart';

import '../domain/contracts/auth_session_storage.dart';

class PreferencesAuthSessionStorage implements AuthSessionStorage {
  const PreferencesAuthSessionStorage(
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
