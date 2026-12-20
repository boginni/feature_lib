import 'package:flutter/material.dart';

import '../components/android_navigation_buttons_widget.dart';
import '../controllers/emulator_screen_controller.dart';
import '../entities/emulator_screen_texts_entity.dart';

class EmulatorScreenActionsView extends StatelessWidget {
  const EmulatorScreenActionsView({
    super.key,
    required this.controller,
    required this.texts,
  });

  final EmulatorScreenController controller;
  final EmulatorScreenTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: texts.turnTheScreen,
          onPressed: controller.turnScreenClockwise,
          icon: const Icon(Icons.screen_rotation),
        ),
        AndroidNavigationButtonsWidget(
          texts: texts,
          onPressed: controller.pressNavigationButton,
        ),
      ],
    );
  }
}
