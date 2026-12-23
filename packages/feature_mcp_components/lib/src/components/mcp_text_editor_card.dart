import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';

/// A text agents read, editable, with saving and going back to the app's default.
class McpTextEditorCard extends StatelessWidget {
  const McpTextEditorCard({
    super.key,
    required this.title,
    required this.controller,
    required this.isEdited,
    required this.isSaving,
    required this.texts,
    required this.onSave,
    required this.onReset,
  });

  final String title;

  final TextEditingController controller;

  /// Whether it differs from the app's default.
  final bool isEdited;

  final bool isSaving;

  final McpConnectionTextsEntity texts;

  final VoidCallback onSave;

  final VoidCallback onReset;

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
            Row(
              spacing: 8,
              children: [
                Expanded(child: Text(title, style: textTheme.titleMedium)),
                if (isEdited) Chip(label: Text(texts.edited)),
                TextButton(
                  onPressed: isEdited && isSaving == false ? onReset : null,
                  child: Text(texts.resetToDefault),
                ),
                FilledButton(
                  onPressed: isSaving ? null : onSave,
                  child: Text(texts.save),
                ),
              ],
            ),
            TextField(
              controller: controller,
              minLines: 4,
              maxLines: null,
              style: textTheme.bodyMedium?.copyWith(fontFamily: 'monospace'),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
    );
  }
}
