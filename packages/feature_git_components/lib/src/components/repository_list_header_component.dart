import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';

class RepositoryListHeaderComponent extends StatelessWidget {
  const RepositoryListHeaderComponent({
    super.key,
    required this.texts,
    required this.onSelectAll,
    required this.onRefresh,
  });

  final GitTextsEntity texts;
  final VoidCallback onSelectAll;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: onSelectAll,
            icon: const Icon(Icons.select_all),
            label: Text(texts.selectAll),
          ),
          const Spacer(),
          IconButton(
            tooltip: texts.refresh,
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}
