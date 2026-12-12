import 'package:flutter/material.dart';

import 'setting_tile_component.dart';

class ActionSettingTile extends StatelessWidget {
  const ActionSettingTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.trailingIcon = Icons.chevron_right,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final IconData trailingIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SettingTileComponent(
        title: title,
        subtitle: subtitle,
        icon: icon,
        keepsControlBeside: true,
        control: Icon(trailingIcon),
      ),
    );
  }
}
