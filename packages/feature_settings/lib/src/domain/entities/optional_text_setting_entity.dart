import 'setting_entity.dart';

class OptionalTextSettingEntity extends SettingEntity<String?> {
  const OptionalTextSettingEntity(
    super.key, {
    super.defaultValue,
    super.storageKey,
  });

  @override
  Object? encode(String? value) => value;

  @override
  String? decode(Object stored) =>
      stored is String && stored.isNotEmpty ? stored : null;
}
