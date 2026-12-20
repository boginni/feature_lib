import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';
import 'file_diff_tile.dart';

class RepositoryChangesCard extends StatelessWidget {
  const RepositoryChangesCard({
    super.key,
    required this.changes,
    required this.messageController,
    required this.isEnabled,
    required this.expandedFiles,
    required this.texts,
    required this.onToggleFile,
  });

  final RepositoryChangesEntity changes;
  final TextEditingController messageController;
  final bool isEnabled;

  /// By the repository's path and the file's: `/code/app/lib/main.dart`.
  final Set<String> expandedFiles;
  final GitTextsEntity texts;
  final ValueSetter<String> onToggleFile;

  @override
  Widget build(BuildContext context) {
    final repository = changes.repository;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              [repository.name, ?changes.workingTree?.branch].join(' · '),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (changes.isGitRepository == false)
              Text(texts.notAGitRepository)
            else if (changes.hasChanges == false)
              Text(texts.nothingToCommit)
            else ...[
              TextField(
                controller: messageController,
                enabled: isEnabled,
                decoration: InputDecoration(
                  labelText: texts.commitMessage,
                  helperText: texts.leaveEmptyToSkipThisRepository,
                ),
              ),

              for (final diff in changes.allFiles)
                FileDiffTile(
                  diff: diff,
                  isExpanded: expandedFiles.contains(
                    '${repository.path}/${diff.path}',
                  ),
                  onToggle: () =>
                      onToggleFile('${repository.path}/${diff.path}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
