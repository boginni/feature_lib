import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import 'diff_line_widget.dart';

class DiffLinesWidget extends StatelessWidget {
  const DiffLinesWidget({
    super.key,
    required this.lines,
  });

  final List<DiffLineEntity> lines;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest,
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final line in lines) DiffLineWidget(line: line),
          ],
        ),
      ),
    );
  }
}
