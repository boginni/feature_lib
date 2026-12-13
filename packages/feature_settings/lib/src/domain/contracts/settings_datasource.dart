abstract interface class SettingsDatasource {
  Future<Map<String, Object>> read();

  /// Only the keys given change, so a file can hold other things too. Values
  /// are what JSON can hold; null forgets the key.
  Future<void> write(Map<String, Object?> changes);
}
