import 'package:flutter/material.dart';

class GitSubmitBar extends StatelessWidget {
  const GitSubmitBar({
    super.key,
    required this.label,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final String label;
  final bool isSubmitting;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 8,
        children: [
          if (isSubmitting)
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          FilledButton(
            onPressed: isSubmitting ? null : onSubmit,
            child: Text(label),
          ),
        ],
      ),
    );
  }
}
