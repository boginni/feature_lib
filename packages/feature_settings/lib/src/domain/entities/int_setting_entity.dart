import 'setting_entity.dart';

class IntSettingEntity extends SettingEntity<int> {
  const IntSettingEntity(
    super.key, {
    required super.defaultValue,
    super.storageKey,
  });

  @override
  Object? encode(int value) => value;

  @override
  int? decode(Object stored) => stored is num ? stored.round() : null;
}
