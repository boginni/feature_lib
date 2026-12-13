import 'package:flutter/material.dart';

import 'setting_tile_component.dart';

class TextSettingTile extends StatelessWidget {
  const TextSettingTile({
    super.key,
    required this.title,
    required this.textController,
    required this.onChanged,
    this.onSubmitted,
    this.subtitle,
    this.error,
    this.hint,
    this.icon,
    this.isObscured = false,
  });

  final String title;
  final TextEditingController textController;

  /// Null disables it.
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? subtitle;
  final String? error;
  final String? hint;
  final IconData? icon;
  final bool isObscured;

  @override
  Widget build(BuildContext context) {
    return SettingTileComponent(
      title: title,
      subtitle: subtitle,
      error: error,
      icon: icon,
      control: TextField(
        controller: textController,
        enabled: onChanged != null,
        obscureText: isObscured,
        decoration: InputDecoration(hintText: hint, isDense: true),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
  }
}
