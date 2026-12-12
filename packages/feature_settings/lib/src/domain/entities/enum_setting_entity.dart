import 'setting_entity.dart';

class EnumSettingEntity<T extends Enum> extends SettingEntity<T> {
  const EnumSettingEntity(
    super.key, {
    required this.values,
    required super.defaultValue,
    super.storageKey,
  });

  final List<T> values;

  @override
  Object? encode(T value) => value.name;

  @override
  T? decode(Object stored) =>
      values.where((value) => value.name == stored).firstOrNull;
}
