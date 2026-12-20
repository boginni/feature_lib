import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_android_emulator/feature_android_emulator.dart';

import 'emulator_fingers_controller.dart';
import 'emulator_frame_image_reader.dart';
import 'emulator_screen_store.dart';

class EmulatorScreenController {
  const EmulatorScreenController(
    this.emulatorScreenRepository, {
    required this.store,
    required this.deviceName,
    required this.fingersController,
    this.frameImageReader = const EmulatorFrameImageReader(),
    this.largestFrameWidth = 540,
    this.largestFrameHeight = 1200,
  });

  final EmulatorScreenRepository emulatorScreenRepository;
  final EmulatorScreenStore store;
  final String? deviceName;
  final EmulatorFingersController fingersController;
  final EmulatorFrameImageReader frameImageReader;
  final int largestFrameWidth;
  final int largestFrameHeight;

  Future<void> init() async {
    final deviceName = this.deviceName;

    if (deviceName == null || deviceName.isEmpty) {
      final failure = EmulatorNotGivenFailure(StackTrace.current);

      store.state = EmulatorScreenStoreState.failure(failure);
      failure.throwError();
    }

    store.state = EmulatorScreenStoreState.loading();

    final result = await emulatorScreenRepository.watchScreen(
      deviceName,
      largestWidth: largestFrameWidth,
      largestHeight: largestFrameHeight,
    );

    if (result.isFailure) {
      store.state = EmulatorScreenStoreState.failure(result.failure);
      result.failure.throwError();
    }

    await store.frameSubscription?.cancel();
    store.frameSubscription = result.success.listen(
      showFrame,
      onError: (Object error, StackTrace stackTrace) {
        final failure = Result<void>.failureFromCatch(
          error,
          stackTrace,
        ).failure;

        store.state = EmulatorScreenStoreState.failure(failure);
        failure.throwError();
      },
      onDone: () {
        store.state = EmulatorScreenStoreState.failure(
          EmulatorNotRunningFailure(deviceName, StackTrace.current),
        );
      },
    );
  }

  Future<void> showFrame(EmulatorFrameEntity frame) async {
    if (store.isDecodingFrame) {
      store.frameWaitingToDecode = frame;

      return;
    }

    store.isDecodingFrame = true;

    final frameImage = await frameImageReader.read(frame);

    store.isDecodingFrame = false;

    final isStillShowingScreen = store.frameSubscription != null;

    if (isStillShowingScreen == false) {
      frameImage.dispose();

      return;
    }

    store.state = EmulatorScreenStoreState.success(
      frameImage: frameImage,
      rotation: frame.rotation,
    );

    final frameWaitingToDecode = store.frameWaitingToDecode;

    if (frameWaitingToDecode != null) {
      store.frameWaitingToDecode = null;
      await showFrame(frameWaitingToDecode);
    }
  }

  void turnScreenClockwise() {
    store.clockwiseQuarterTurns = (store.clockwiseQuarterTurns + 1) % 4;
  }

  void pressNavigationButton(AndroidNavigationButtonEnum button) {
    final deviceName = this.deviceName;

    if (deviceName == null) {
      return;
    }

    final result = emulatorScreenRepository.pressNavigationButton(
      deviceName,
      button,
    );

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> close() async {
    final deviceName = this.deviceName;

    fingersController.liftAllHeldFingers();
    await store.frameSubscription?.cancel();
    store.frameSubscription = null;
    store.frameWaitingToDecode = null;
    store.touchingPointerIds.clear();

    if (deviceName == null) {
      return;
    }

    final result = await emulatorScreenRepository.closeScreen(deviceName);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
