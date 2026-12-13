import 'package:flutter/material.dart';

class GitFactWidget extends StatelessWidget {
  const GitFactWidget({
    super.key,
    required this.icon,
    required this.text,
    required this.tooltip,
    this.color,
  });

  final IconData icon;
  final String text;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 2,
        children: [
          Icon(icon, size: 14, color: color),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
