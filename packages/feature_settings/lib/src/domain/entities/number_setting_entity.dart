import 'setting_entity.dart';

class NumberSettingEntity extends SettingEntity<double> {
  const NumberSettingEntity(
    super.key, {
    required super.defaultValue,
    super.storageKey,
  });

  @override
  Object? encode(double value) => value;

  @override
  double? decode(Object stored) => stored is num ? stored.toDouble() : null;
}
