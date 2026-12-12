import 'package:flutter/material.dart';

class AuthHeadingComponent extends StatelessWidget {
  const AuthHeadingComponent({
    super.key,
    required this.title,
    this.description,
  });

  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final description = this.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: textTheme.headlineSmall),
        ),
        if (description != null) Text(description, style: textTheme.bodyMedium),
      ],
    );
  }
}
