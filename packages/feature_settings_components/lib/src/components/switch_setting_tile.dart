import 'package:flutter/material.dart';

import 'setting_tile_component.dart';

class SwitchSettingTile extends StatelessWidget {
  const SwitchSettingTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.error,
    this.icon,
  });

  final String title;
  final bool value;

  /// Null disables it.
  final ValueChanged<bool>? onChanged;
  final String? subtitle;
  final String? error;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;

    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged(!value),
        child: SettingTileComponent(
          title: title,
          subtitle: subtitle,
          error: error,
          icon: icon,
          keepsControlBeside: true,
          control: Switch(value: value, onChanged: onChanged),
        ),
      ),
    );
  }
}
