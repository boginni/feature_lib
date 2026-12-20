import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../entities/emulator_screen_texts_entity.dart';
import '../entities/held_finger_entity.dart';
import '../entities/key_finger_entity.dart';
import '../entities/pointer_action_enum.dart';
import '../entities/screen_point_entity.dart';
import 'finger_markers_widget.dart';

class EmulatorScreenViewComponent extends StatelessWidget {
  const EmulatorScreenViewComponent({
    super.key,
    required this.frameImage,
    required this.clockwiseQuarterTurns,
    required this.heldFingers,
    required this.keyFingers,
    required this.pressedKeyIds,
    required this.pointWaitingForKey,
    required this.texts,
    required this.onPointerPressed,
    required this.onPointerMoved,
    required this.onPointerReleased,
  });

  final ui.Image frameImage;
  final int clockwiseQuarterTurns;
  final List<HeldFingerEntity> heldFingers;
  final List<KeyFingerEntity> keyFingers;
  final Set<int> pressedKeyIds;
  final ScreenPointEntity? pointWaitingForKey;
  final EmulatorScreenTextsEntity texts;
  final void Function(int, ScreenPointEntity, PointerActionEnum)
  onPointerPressed;
  final void Function(int, ScreenPointEntity) onPointerMoved;
  final void Function(int, ScreenPointEntity) onPointerReleased;

  @override
  Widget build(BuildContext context) {
    final isTurnedSideways = clockwiseQuarterTurns.isOdd;
    final frameAspectRatio = frameImage.width / frameImage.height;

    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: isTurnedSideways
              ? 1 / frameAspectRatio
              : frameAspectRatio,
          child: RotatedBox(
            quarterTurns: clockwiseQuarterTurns,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenSize = constraints.biggest;

                ScreenPointEntity pointOf(PointerEvent event) {
                  return ScreenPointEntity(
                    shareOfWidthFromLeft:
                        event.localPosition.dx / screenSize.width,
                    shareOfHeightFromTop:
                        event.localPosition.dy / screenSize.height,
                  );
                }

                PointerActionEnum actionOfPressedKeys() {
                  final keyboard = HardwareKeyboard.instance;

                  if (keyboard.isControlPressed) {
                    return PointerActionEnum.holdFinger;
                  }

                  if (keyboard.isShiftPressed) {
                    return PointerActionEnum.bindKey;
                  }

                  return PointerActionEnum.touch;
                }

                return Listener(
                  onPointerDown: (event) => onPointerPressed(
                    event.pointer,
                    pointOf(event),
                    actionOfPressedKeys(),
                  ),
                  onPointerMove: (event) =>
                      onPointerMoved(event.pointer, pointOf(event)),
                  onPointerUp: (event) =>
                      onPointerReleased(event.pointer, pointOf(event)),
                  onPointerCancel: (event) =>
                      onPointerReleased(event.pointer, pointOf(event)),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.precise,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        RawImage(
                          image: frameImage,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.medium,
                        ),
                        FingerMarkersWidget(
                          screenSize: screenSize,
                          clockwiseQuarterTurns: clockwiseQuarterTurns,
                          heldFingers: heldFingers,
                          keyFingers: keyFingers,
                          pressedKeyIds: pressedKeyIds,
                          pointWaitingForKey: pointWaitingForKey,
                          pressAKeyText: texts.pressAKey,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
