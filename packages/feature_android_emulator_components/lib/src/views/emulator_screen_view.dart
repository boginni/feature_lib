import 'dart:async';

import 'package:flutter/material.dart';

import '../components/emulator_screen_failure_component.dart';
import '../components/emulator_screen_view_component.dart';
import '../components/fingers_hint_widget.dart';
import '../controllers/emulator_screen_controller.dart';
import '../controllers/emulator_screen_store.dart';
import '../entities/emulator_screen_texts_entity.dart';

class EmulatorScreenView extends StatefulWidget {
  const EmulatorScreenView({
    super.key,
    required this.controller,
    required this.texts,
  });

  final EmulatorScreenController controller;
  final EmulatorScreenTextsEntity texts;

  @override
  State<EmulatorScreenView> createState() => _EmulatorScreenViewState();
}

class _EmulatorScreenViewState extends State<EmulatorScreenView> {
  EmulatorScreenController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(controller.init());
    });
  }

  @override
  void dispose() {
    unawaited(controller.close());
    super.dispose();
  }

  KeyEventResult onKeyEvent(FocusNode focusNode, KeyEvent event) {
    final isFingerKey = controller.fingersController.handleKey(event);

    return isFingerKey ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final store = controller.store;
    final fingersController = controller.fingersController;

    return Focus(
      focusNode: store.focusNode,
      autofocus: true,
      onKeyEvent: onKeyEvent,
      child: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
            EmulatorScreenStoreInitialState() => const Offstage(),
            EmulatorScreenStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            EmulatorScreenStoreSuccessState(:final frameImage) => Column(
              children: [
                Expanded(
                  child: EmulatorScreenViewComponent(
                    frameImage: frameImage,
                    clockwiseQuarterTurns: store.clockwiseQuarterTurns,
                    heldFingers: store.heldFingers,
                    keyFingers: store.keyFingers,
                    pressedKeyIds: store.pressedKeyIds,
                    pointWaitingForKey: store.pointWaitingForKey,
                    texts: widget.texts,
                    onPointerPressed: fingersController.pressPointer,
                    onPointerMoved: fingersController.movePointer,
                    onPointerReleased: fingersController.releasePointer,
                  ),
                ),
                FingersHintWidget(text: widget.texts.howToUseFingers),
              ],
            ),
            EmulatorScreenStoreFailureState(:final failure) =>
              EmulatorScreenFailureComponent(
                failure: failure,
                texts: widget.texts,
                onTryAgain: controller.init,
              ),
          };
        },
      ),
    );
  }
}
