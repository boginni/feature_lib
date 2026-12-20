import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_android_emulator/feature_android_emulator.dart';
import 'package:flutter/material.dart';

import '../entities/emulator_screen_texts_entity.dart';

class EmulatorScreenFailureComponent extends StatelessWidget {
  const EmulatorScreenFailureComponent({
    super.key,
    required this.failure,
    required this.texts,
    required this.onTryAgain,
  });

  final Failure failure;
  final EmulatorScreenTextsEntity texts;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final failureTitle = switch (failure) {
      EmulatorNotGivenFailure() => texts.noEmulatorWasGiven,
      EmulatorNotRunningFailure() => texts.thisEmulatorIsNotRunning,
      UnsupportedPlatformFailure() => texts.needsLinux,
      _ => texts.couldNotShowTheEmulatorScreen,
    };

    final canTryAgain = failure is! EmulatorNotGivenFailure;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(failureTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (failure is EmulatorNotRunningFailure)
            Text(texts.startItThenTryAgain),
          const SizedBox(height: 16),
          if (canTryAgain)
            FilledButton.tonal(
              onPressed: onTryAgain,
              child: Text(texts.tryAgain),
            ),
        ],
      ),
    );
  }
}
