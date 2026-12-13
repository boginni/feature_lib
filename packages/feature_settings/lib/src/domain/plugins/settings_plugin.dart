import '../entities/setting_entity.dart';

abstract class SettingsPlugin {
  const SettingsPlugin();

  /// One with the key of an earlier plugin's setting takes its place.
  List<SettingEntity<Object?>> get settings;
}
