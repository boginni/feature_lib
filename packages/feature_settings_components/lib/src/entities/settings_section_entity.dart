import 'package:flutter/widgets.dart';

class SettingsSectionEntity {
  const SettingsSectionEntity({
    required this.id,
    required this.title,
    required this.children,
    this.icon,
  });

  final String id;
  final String title;
  final IconData? icon;
  final List<Widget> children;
}
