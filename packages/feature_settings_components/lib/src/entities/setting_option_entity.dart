import 'package:flutter/widgets.dart';

class SettingOptionEntity<T> {
  const SettingOptionEntity({
    required this.value,
    required this.label,
    this.icon,
    this.description,
  });

  final T value;
  final String label;
  final IconData? icon;
  final String? description;
}
