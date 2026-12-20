import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../entities/android_navigation_button_enum.dart';
import '../entities/emulator_frame_entity.dart';
import '../entities/emulator_screen_rotation_enum.dart';
import '../entities/screen_touch_entity.dart';

abstract interface class EmulatorScreenRepository {
  Future<Result<Stream<EmulatorFrameEntity>>> watchScreen(
    String deviceName, {
    required int largestWidth,
    required int largestHeight,
  });

  Result<void> sendTouches(
    String deviceName,
    List<ScreenTouchEntity> touches,
    EmulatorScreenRotationEnum rotation,
  );

  Result<void> pressNavigationButton(
    String deviceName,
    AndroidNavigationButtonEnum button,
  );

  Future<Result<void>> closeScreen(String deviceName);
}
