import 'dart:ui' as ui;

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_android_emulator/feature_android_emulator.dart';
import 'package:feature_android_emulator_components/feature_android_emulator_components.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockEmulatorScreenRepository extends Mock
    implements EmulatorScreenRepository {}

class MockImage extends Mock implements ui.Image {}

const deviceName = 'Pixel_6';

const jumpButton = ScreenPointEntity(
  shareOfWidthFromLeft: 0.8,
  shareOfHeightFromTop: 0.7,
);

KeyDownEvent keyDownOf(LogicalKeyboardKey key) => KeyDownEvent(
  physicalKey: PhysicalKeyboardKey.keyQ,
  logicalKey: key,
  timeStamp: Duration.zero,
);

KeyUpEvent keyUpOf(LogicalKeyboardKey key) => KeyUpEvent(
  physicalKey: PhysicalKeyboardKey.keyQ,
  logicalKey: key,
  timeStamp: Duration.zero,
);

void main() {
  late MockEmulatorScreenRepository repository;
  late EmulatorScreenStore store;
  late EmulatorFingersController controller;

  setUpAll(() {
    registerFallbackValue(EmulatorScreenRotationEnum.portrait);
  });

  setUp(() {
    repository = MockEmulatorScreenRepository();
    store = EmulatorScreenStore();
    controller = EmulatorFingersController(
      repository,
      store: store,
      deviceName: deviceName,
    );
    store.state = EmulatorScreenStoreState.success(
      frameImage: MockImage(),
      rotation: EmulatorScreenRotationEnum.portrait,
    );

    when(
      () => repository.sendTouches(any(), any(), any()),
    ).thenReturn(const Result.success());
  });

  List<ScreenTouchEntity> sentTouches() {
    return [
      for (final touches in verify(
        () => repository.sendTouches(deviceName, captureAny(), any()),
      ).captured)
        ...(touches as List<ScreenTouchEntity>),
    ];
  }

  test(
    'given a ctrl+click when it is on an empty spot then a finger stays pressed there',
    () {
      controller.pressPointer(1, jumpButton, PointerActionEnum.holdFinger);
      controller.releasePointer(1, jumpButton);

      final touches = sentTouches();

      expect(store.heldFingers, hasLength(1));
      expect(touches.single.isTouching, isTrue);
      expect(touches.single.shareOfWidthFromLeft, 0.8);
    },
  );

  test(
    'given a held finger when ctrl+clicking next to it then it is lifted',
    () {
      controller.pressPointer(1, jumpButton, PointerActionEnum.holdFinger);
      controller.pressPointer(
        2,
        const ScreenPointEntity(
          shareOfWidthFromLeft: 0.81,
          shareOfHeightFromTop: 0.7,
        ),
        PointerActionEnum.holdFinger,
      );

      final touches = sentTouches();

      expect(store.heldFingers, isEmpty);
      expect(touches.map((touch) => touch.isTouching), [true, false]);
      expect(touches.first.fingerId, touches.last.fingerId);
    },
  );

  test(
    'given a shift+click and then a key when the key is held then a finger presses that spot until it is let go',
    () {
      controller.pressPointer(1, jumpButton, PointerActionEnum.bindKey);
      controller.handleKey(keyDownOf(LogicalKeyboardKey.space));

      expect(store.pointWaitingForKey, isNull);
      expect(store.keyFingers.single.keyLabel, 'Space');

      final isPressHandled = controller.handleKey(
        keyDownOf(LogicalKeyboardKey.space),
      );

      expect(isPressHandled, isTrue);
      expect(store.pressedKeyIds, {LogicalKeyboardKey.space.keyId});

      controller.handleKey(keyUpOf(LogicalKeyboardKey.space));

      final touches = sentTouches();

      expect(touches.map((touch) => touch.isTouching), [true, false]);
      expect(touches.first.shareOfHeightFromTop, 0.7);
      expect(store.pressedKeyIds, isEmpty);
    },
  );

  test(
    'given a key with no finger when pressed then it is left for the rest of the app',
    () {
      expect(controller.handleKey(keyDownOf(LogicalKeyboardKey.keyA)), isFalse);
      verifyNever(() => repository.sendTouches(any(), any(), any()));
    },
  );

  test(
    'given two held fingers when escape is pressed then both are lifted',
    () {
      controller.pressPointer(1, jumpButton, PointerActionEnum.holdFinger);
      controller.pressPointer(
        2,
        const ScreenPointEntity(
          shareOfWidthFromLeft: 0.2,
          shareOfHeightFromTop: 0.7,
        ),
        PointerActionEnum.holdFinger,
      );
      controller.handleKey(keyDownOf(LogicalKeyboardKey.escape));

      final touches = sentTouches();

      expect(store.heldFingers, isEmpty);
      expect(touches.map((touch) => touch.isTouching), [
        true,
        true,
        false,
        false,
      ]);
    },
  );

  test(
    'given a held finger when the mouse drags elsewhere then both fingers are down at once',
    () {
      controller.pressPointer(1, jumpButton, PointerActionEnum.holdFinger);
      controller.releasePointer(1, jumpButton);
      controller.pressPointer(
        2,
        const ScreenPointEntity(
          shareOfWidthFromLeft: 0.2,
          shareOfHeightFromTop: 0.7,
        ),
        PointerActionEnum.touch,
      );

      final touches = sentTouches();

      expect(touches.map((touch) => touch.isTouching), [true, true]);
      expect(touches.first.fingerId, isNot(touches.last.fingerId));
    },
  );
}
