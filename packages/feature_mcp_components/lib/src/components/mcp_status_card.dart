import 'package:flutter/material.dart';

/// One thing about the MCP server, with whether it is ready, and its details below.
class McpStatusCard extends StatelessWidget {
  const McpStatusCard({
    super.key,
    required this.icon,
    required this.title,
    required this.statusText,
    required this.isReady,
    required this.children,
    this.isProblemWhenNotReady = true,
  });

  final IconData icon;

  final String title;

  final String statusText;

  final bool isReady;

  final List<Widget> children;

  /// Whether not being ready is a problem; false when it's only how things are, as no agent connected now.
  final bool isProblemWhenNotReady;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final notReadyColor = isProblemWhenNotReady
        ? colorScheme.error
        : colorScheme.onSurfaceVariant;
    final notReadyIcon = isProblemWhenNotReady
        ? Icons.error_outline
        : Icons.circle_outlined;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: Chip(
              avatar: Icon(
                isReady ? Icons.check_circle : notReadyIcon,
                size: 16,
                color: isReady ? Colors.green : notReadyColor,
              ),
              label: Text(statusText),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}
