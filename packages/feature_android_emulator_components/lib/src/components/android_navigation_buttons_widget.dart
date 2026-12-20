import 'package:feature_android_emulator/feature_android_emulator.dart';
import 'package:flutter/material.dart';

import '../entities/emulator_screen_texts_entity.dart';

class AndroidNavigationButtonsWidget extends StatelessWidget {
  const AndroidNavigationButtonsWidget({
    super.key,
    required this.texts,
    required this.onPressed,
  });

  final EmulatorScreenTextsEntity texts;
  final ValueChanged<AndroidNavigationButtonEnum> onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: texts.back,
          onPressed: () => onPressed(AndroidNavigationButtonEnum.back),
          icon: const Icon(Icons.arrow_back),
        ),
        IconButton(
          tooltip: texts.home,
          onPressed: () => onPressed(AndroidNavigationButtonEnum.home),
          icon: const Icon(Icons.circle_outlined),
        ),
        IconButton(
          tooltip: texts.recentApps,
          onPressed: () => onPressed(AndroidNavigationButtonEnum.recentApps),
          icon: const Icon(Icons.crop_square),
        ),
      ],
    );
  }
}
