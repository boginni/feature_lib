import 'package:flutter/material.dart';

class SandboxInboxButtonComponent extends StatelessWidget {
  const SandboxInboxButtonComponent({
    super.key,
    required this.label,
    required this.messageCount,
    required this.onPressed,
  });

  final String label;
  final int messageCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Badge.count(
      count: messageCount,
      isLabelVisible: messageCount > 0,
      child: FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Icons.science_outlined),
        label: Text(label),
      ),
    );
  }
}
