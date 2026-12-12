import 'setting_entity.dart';

class TextSettingEntity extends SettingEntity<String> {
  const TextSettingEntity(
    super.key, {
    super.defaultValue = '',
    super.storageKey,
  });

  @override
  Object? encode(String value) => value;

  @override
  String? decode(Object stored) => stored is String ? stored : null;
}
