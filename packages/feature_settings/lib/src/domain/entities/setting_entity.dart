abstract class SettingEntity<T> {
  const SettingEntity(
    this.key, {
    required this.defaultValue,
    String? storageKey,
  }) : storageKey = storageKey ?? key;

  /// What the setting is called in code; a plugin replaces one by its key.
  final String key;

  /// What it is saved under.
  final String storageKey;

  final T defaultValue;

  Object? encode(T value);

  /// Null when the stored value can't be read: the default is used instead.
  T? decode(Object stored);
}
