import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

class DiffLineWidget extends StatelessWidget {
  const DiffLineWidget({
    super.key,
    required this.line,
    this.addedColor = const Color(0x3328A745),
    this.removedColor = const Color(0x33D73A49),
  });

  final DiffLineEntity line;
  final Color addedColor;
  final Color removedColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      height: 1.4,
    );

    return ColoredBox(
      color: switch (line.kind) {
        DiffLineKindEnum.added => addedColor,
        DiffLineKindEnum.removed => removedColor,
        DiffLineKindEnum.hunk => theme.colorScheme.surfaceContainerHigh,
        DiffLineKindEnum.context => Colors.transparent,
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          switch (line.kind) {
            DiffLineKindEnum.added => '+ ${line.text}',
            DiffLineKindEnum.removed => '- ${line.text}',
            DiffLineKindEnum.context => '  ${line.text}',
            DiffLineKindEnum.hunk => line.text,
          },
          style: line.kind == DiffLineKindEnum.hunk
              ? style?.copyWith(color: theme.colorScheme.outline)
              : style,
        ),
      ),
    );
  }
}
