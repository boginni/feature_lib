import '../entities/enum_setting_entity.dart';
import '../entities/optional_text_setting_entity.dart';
import '../entities/theme_mode_enum.dart';

abstract final class AppearanceSettings {
  static const themeMode = EnumSettingEntity<ThemeModeEnum>(
    'themeMode',
    values: ThemeModeEnum.values,
    defaultValue: ThemeModeEnum.system,
  );

  // A language code ('pt'). Null follows the system.
  static const language = OptionalTextSettingEntity('language');
}
