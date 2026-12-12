import 'package:flutter/material.dart';

import 'auth_heading_component.dart';

class AuthMessageComponent extends StatelessWidget {
  const AuthMessageComponent({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
        AuthHeadingComponent(title: title, description: description),
        FilledButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}
