import '../entities/setting_entity.dart';
import 'appearance_settings.dart';
import 'settings_plugin.dart';

class AppearanceSettingsPlugin extends SettingsPlugin {
  const AppearanceSettingsPlugin();

  @override
  List<SettingEntity<Object?>> get settings => const [
    AppearanceSettings.themeMode,
    AppearanceSettings.language,
  ];
}
