import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:feature_android_emulator_components/feature_android_emulator_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const texts = EmulatorScreenTextsEntity(
    turnTheScreen: 'Turn the screen',
    back: 'Back',
    home: 'Home',
    recentApps: 'Recent apps',
    noEmulatorWasGiven: 'No emulator was given',
    thisEmulatorIsNotRunning: 'Not running',
    startItThenTryAgain: 'Start it',
    couldNotShowTheEmulatorScreen: 'Could not show',
    needsLinux: 'Needs Linux',
    tryAgain: 'Try again',
    pressAKey: 'Press a key',
    howToUseFingers: 'Ctrl+click',
  );

  Future<List<PressedPointerRecord>> tapThroughView(
    WidgetTester tester, {
    required int clockwiseQuarterTurns,
    required Offset shareOfShownView,
  }) async {
    final touches = <PressedPointerRecord>[];
    final frameImage = await tester.runAsync<ui.Image>(
      () => createTestImage(width: 100, height: 200),
    );

    tester.view.physicalSize = const Size(800, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: EmulatorScreenViewComponent(
          frameImage: frameImage!,
          clockwiseQuarterTurns: clockwiseQuarterTurns,
          heldFingers: const [],
          keyFingers: const [],
          pressedKeyIds: const {},
          pointWaitingForKey: null,
          texts: texts,
          onPointerPressed: (pointerId, point, action) =>
              touches.add(PressedPointerRecord(point, action, isPressed: true)),
          onPointerMoved: (pointerId, point) {},
          onPointerReleased: (pointerId, point) => touches.add(
            PressedPointerRecord(
              point,
              PointerActionEnum.touch,
              isPressed: false,
            ),
          ),
        ),
      ),
    );

    final shownView = tester.getRect(find.byType(RotatedBox));

    await tester.tapAt(
      shownView.topLeft +
          Offset(
            shownView.width * shareOfShownView.dx,
            shownView.height * shareOfShownView.dy,
          ),
    );

    return touches;
  }

  testWidgets(
    'given an upright view when tapped then the finger goes down and up at the same share',
    (tester) async {
      final touches = await tapThroughView(
        tester,
        clockwiseQuarterTurns: 0,
        shareOfShownView: const Offset(0.25, 0.4),
      );

      expect(touches.map((touch) => touch.isPressed), [true, false]);
      expect(touches.first.point.shareOfWidthFromLeft, closeTo(0.25, 0.01));
      expect(touches.first.point.shareOfHeightFromTop, closeTo(0.4, 0.01));
    },
  );

  testWidgets(
    'given a view turned counter-clockwise when tapped then the touch is placed on the unturned frame',
    (tester) async {
      final touches = await tapThroughView(
        tester,
        clockwiseQuarterTurns: 3,
        shareOfShownView: const Offset(0.25, 0.4),
      );

      expect(touches.first.point.shareOfWidthFromLeft, closeTo(0.6, 0.01));
      expect(touches.first.point.shareOfHeightFromTop, closeTo(0.25, 0.01));
    },
  );

  testWidgets(
    'given ctrl is held when the view is clicked then the click holds a finger',
    (tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);

      final touches = await tapThroughView(
        tester,
        clockwiseQuarterTurns: 0,
        shareOfShownView: const Offset(0.5, 0.5),
      );

      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

      expect(touches.first.action, PointerActionEnum.holdFinger);
    },
  );

  testWidgets(
    'given a view turned sideways when shown then it is wider than tall',
    (tester) async {
      await tapThroughView(
        tester,
        clockwiseQuarterTurns: 1,
        shareOfShownView: const Offset(0.5, 0.5),
      );

      final shownView = tester.getRect(find.byType(RotatedBox));

      expect(shownView.width, greaterThan(shownView.height));
    },
  );
}

class PressedPointerRecord {
  const PressedPointerRecord(
    this.point,
    this.action, {
    required this.isPressed,
  });

  final ScreenPointEntity point;
  final PointerActionEnum action;
  final bool isPressed;
}
