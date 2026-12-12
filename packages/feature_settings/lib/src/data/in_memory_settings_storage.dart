import '../domain/contracts/settings_storage.dart';

class InMemorySettingsStorage implements SettingsStorage {
  InMemorySettingsStorage([Map<String, Object> initial = const {}])
    : values = {...initial};

  final Map<String, Object> values;

  @override
  Future<Map<String, Object>> read() async => {...values};

  @override
  Future<void> write(Map<String, Object?> changes) async {
    for (final MapEntry(:key, :value) in changes.entries) {
      if (value == null) {
        values.remove(key);
      } else {
        values[key] = value;
      }
    }
  }
}
