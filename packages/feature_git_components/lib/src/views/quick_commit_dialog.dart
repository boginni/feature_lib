import 'package:flutter/material.dart';

import '../components/git_action_result_tile.dart';
import '../controllers/quick_commit_store.dart';
import '../entities/git_texts_entity.dart';

class QuickCommitDialog extends StatelessWidget {
  const QuickCommitDialog({
    super.key,
    required this.store,
    required this.texts,
    required this.onCommit,
  });

  final QuickCommitStore store;
  final GitTextsEntity texts;
  final VoidCallback onCommit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final results = store.results;
        final isCommitting = store.isCommitting;
        final repositoryNames = [
          for (final repository in store.repositories) repository.name,
        ];

        return AlertDialog(
          title: Text(texts.oneMessageForAll),
          scrollable: true,
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(texts.commitsAllChangesInX(repositoryNames.join(', '))),
                if (results == null)
                  Form(
                    key: store.formKey,
                    child: TextFormField(
                      controller: store.messageController,
                      autofocus: true,
                      enabled: !isCommitting,
                      onFieldSubmitted: (_) => onCommit(),
                      validator: (value) => (value?.trim().isEmpty ?? true)
                          ? texts.messageCannotBeEmpty
                          : null,
                      decoration: InputDecoration(
                        labelText: texts.commitMessage,
                      ),
                    ),
                  )
                else
                  for (final result in results)
                    GitActionResultTile(result: result),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isCommitting
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(results == null ? texts.cancel : texts.close),
            ),
            if (results == null)
              FilledButton(
                onPressed: isCommitting ? null : onCommit,
                child: Text(texts.commit),
              ),
          ],
        );
      },
    );
  }
}
