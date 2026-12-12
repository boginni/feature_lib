import 'package:flutter/material.dart';

class SettingTileComponent extends StatelessWidget {
  const SettingTileComponent({
    super.key,
    required this.title,
    required this.control,
    this.subtitle,
    this.error,
    this.icon,
    this.narrowWidth = 480,
    this.keepsControlBeside = false,
  });

  final String title;
  final String? subtitle;
  final String? error;
  final IconData? icon;
  final Widget control;
  final double narrowWidth;
  final bool keepsControlBeside;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = this.subtitle;
    final error = this.error;
    final icon = this.icon;

    final description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(title, style: theme.textTheme.bodyLarge),
        if (subtitle != null)
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (error != null)
          Text(
            error,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isBeside =
            keepsControlBeside || constraints.maxWidth >= narrowWidth;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 16,
            children: [
              if (icon != null)
                Icon(icon, color: theme.colorScheme.onSurfaceVariant),
              if (isBeside) ...[
                Expanded(child: description),
                if (keepsControlBeside)
                  control
                else
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: control,
                    ),
                  ),
              ] else
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [description, control],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
