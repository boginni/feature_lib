import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';
import 'repository_status_tile.dart';

class RepositoryListComponent extends StatelessWidget {
  const RepositoryListComponent({
    super.key,
    required this.statuses,
    required this.selectedPaths,
    required this.texts,
    required this.onToggleRepository,
  });

  final List<RepositoryStatusEntity> statuses;
  final Set<String> selectedPaths;
  final GitTextsEntity texts;
  final ValueSetter<GitRepositoryEntity> onToggleRepository;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: statuses.length,
      itemBuilder: (context, index) {
        final status = statuses[index];

        return RepositoryStatusTile(
          status: status,
          isSelected: selectedPaths.contains(status.repository.path),
          texts: texts,
          onToggle: () => onToggleRepository(status.repository),
        );
      },
    );
  }
}
