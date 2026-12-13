import 'package:flutter/material.dart';

import 'setting_tile_component.dart';

class SliderSettingTile extends StatelessWidget {
  const SliderSettingTile({
    super.key,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.valueLabel,
    required this.onChanged,
    this.onChangeEnd,
    this.divisions,
    this.subtitle,
    this.error,
    this.icon,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final String valueLabel;

  /// While it is dragged. Null disables it.
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final int? divisions;
  final String? subtitle;
  final String? error;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SettingTileComponent(
      title: title,
      subtitle: subtitle,
      error: error,
      icon: icon,
      control: Row(
        children: [
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
          Text(valueLabel),
        ],
      ),
    );
  }
}
