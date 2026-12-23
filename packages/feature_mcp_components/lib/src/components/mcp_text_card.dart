import 'package:flutter/material.dart';

/// A titled block of text an agent receives or sends, as it is.
class McpTextCard extends StatelessWidget {
  const McpTextCard({super.key, required this.title, required this.text});

  final String title;

  final String text;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(title, style: textTheme.titleMedium),
            SelectableText(
              text,
              style: textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }
}
