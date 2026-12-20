import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_android_emulator/feature_android_emulator.dart';
import 'package:feature_android_emulator_components/feature_android_emulator_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockEmulatorScreenRepository extends Mock
    implements EmulatorScreenRepository {}

class MockEmulatorFrameImageReader extends Mock
    implements EmulatorFrameImageReader {}

class MockImage extends Mock implements ui.Image {}

const deviceName = 'Pixel_6';

final landscapeFrame = EmulatorFrameEntity(
  width: 2,
  height: 1,
  rgbaPixels: Uint8List(8),
  rotation: EmulatorScreenRotationEnum.landscape,
);

void main() {
  late MockEmulatorScreenRepository repository;
  late EmulatorScreenStore store;
  late MockEmulatorFrameImageReader frameImageReader;

  setUpAll(() {
    registerFallbackValue(EmulatorScreenRotationEnum.portrait);
  });

  setUp(() {
    repository = MockEmulatorScreenRepository();
    store = EmulatorScreenStore();
    frameImageReader = MockEmulatorFrameImageReader();

    when(
      () => frameImageReader.read(landscapeFrame),
    ).thenAnswer((_) async => MockImage());

    when(
      () => repository.sendTouches(any(), any(), any()),
    ).thenReturn(const Result.success());
    when(
      () => repository.closeScreen(any()),
    ).thenAnswer((_) async => const Result.success());
  });

  EmulatorScreenController controllerFor(String? givenDeviceName) {
    return EmulatorScreenController(
      repository,
      store: store,
      deviceName: givenDeviceName,
      fingersController: EmulatorFingersController(
        repository,
        store: store,
        deviceName: givenDeviceName,
      ),
      frameImageReader: frameImageReader,
    );
  }

  test(
    'given no device name when opening the screen then the state says no emulator was given',
    () async {
      await expectLater(controllerFor(null).init(), throwsA(isA<Failure>()));

      final state = store.state;

      expect(state, isA<EmulatorScreenStoreFailureState>());
      expect(
        (state as EmulatorScreenStoreFailureState).failure,
        isA<EmulatorNotGivenFailure>(),
      );
    },
  );

  test(
    'given an emulator that is off when opening the screen then the state says it is not running',
    () async {
      when(
        () => repository.watchScreen(
          deviceName,
          largestWidth: any(named: 'largestWidth'),
          largestHeight: any(named: 'largestHeight'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(
          EmulatorNotRunningFailure(deviceName, StackTrace.empty),
        ),
      );

      await expectLater(
        controllerFor(deviceName).init(),
        throwsA(isA<EmulatorNotRunningFailure>()),
      );

      expect(store.state, isA<EmulatorScreenStoreFailureState>());
    },
  );

  test(
    'given a landscape frame is shown when touched then the touch is sent with its rotation',
    () async {
      final frames = StreamController<EmulatorFrameEntity>();

      when(
        () => repository.watchScreen(
          deviceName,
          largestWidth: any(named: 'largestWidth'),
          largestHeight: any(named: 'largestHeight'),
        ),
      ).thenAnswer((_) async => Result.success(frames.stream));

      final controller = controllerFor(deviceName);

      await controller.init();
      frames.add(landscapeFrame);
      await Future<void>.delayed(Duration.zero);

      expect(store.state, isA<EmulatorScreenStoreSuccessState>());
      expect(
        (store.state as EmulatorScreenStoreSuccessState).frameImage,
        isA<ui.Image>(),
      );

      controller.fingersController.pressPointer(
        5,
        const ScreenPointEntity(
          shareOfWidthFromLeft: 0.5,
          shareOfHeightFromTop: 0.5,
        ),
        PointerActionEnum.touch,
      );

      final sentTouches =
          verify(
                () => repository.sendTouches(
                  deviceName,
                  captureAny(),
                  EmulatorScreenRotationEnum.landscape,
                ),
              ).captured.single
              as List<ScreenTouchEntity>;

      expect(sentTouches.single.fingerId, 5);
      expect(sentTouches.single.isTouching, isTrue);

      await controller.close();
      await frames.close();
    },
  );

  test(
    'given the screen is turned four times when turning then it is back upright',
    () {
      final controller = controllerFor(deviceName);
      final quarterTurnsSeen = <int>[];

      for (var turn = 0; turn < 4; turn++) {
        controller.turnScreenClockwise();
        quarterTurnsSeen.add(store.clockwiseQuarterTurns);
      }

      expect(quarterTurnsSeen, [1, 2, 3, 0]);
    },
  );
}
