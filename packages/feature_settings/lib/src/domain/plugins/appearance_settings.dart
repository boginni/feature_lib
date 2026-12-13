import '../entities/enum_setting_entity.dart';
import '../entities/optional_text_setting_entity.dart';
import '../entities/setting_entity.dart';
import '../entities/theme_mode_enum.dart';
import 'settings_plugin.dart';

class AppearanceSettings extends SettingsPlugin {
  const AppearanceSettings();

  static const themeMode = EnumSettingEntity<ThemeModeEnum>(
    'themeMode',
    values: ThemeModeEnum.values,
    defaultValue: ThemeModeEnum.system,
  );

  /// A language code ('pt'). Null follows the system.
  static const language = OptionalTextSettingEntity('language');

  @override
  List<SettingEntity<Object?>> get settings => const [themeMode, language];
}
