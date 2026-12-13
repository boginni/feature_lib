import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';

class GitFailureComponent extends StatelessWidget {
  const GitFailureComponent({
    super.key,
    required this.failure,
    required this.texts,
    required this.onRetry,
  });

  final Failure failure;
  final GitTextsEntity texts;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          SelectableText(failure.toString(), textAlign: TextAlign.center),
          OutlinedButton(onPressed: onRetry, child: Text(texts.tryAgain)),
        ],
      ),
    );
  }
}
