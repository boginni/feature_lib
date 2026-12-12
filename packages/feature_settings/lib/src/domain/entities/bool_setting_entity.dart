import 'setting_entity.dart';

class BoolSettingEntity extends SettingEntity<bool> {
  const BoolSettingEntity(
    super.key, {
    super.defaultValue = false,
    super.storageKey,
  });

  @override
  Object? encode(bool value) => value;

  @override
  bool? decode(Object stored) => stored is bool ? stored : null;
}
