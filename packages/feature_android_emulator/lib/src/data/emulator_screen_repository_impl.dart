import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:platform_io/platform_io.dart';

import '../domain/entities/android_navigation_button_enum.dart';
import '../domain/entities/emulator_frame_entity.dart';
import '../domain/entities/emulator_screen_rotation_enum.dart';
import '../domain/entities/screen_touch_entity.dart';
import '../domain/failures/emulator_not_running_failure.dart';
import '../domain/contracts/emulator_screen_repository.dart';
import 'emulator_connection_datasource.dart';
import 'emulator_control_datasource.dart';
import 'emulator_messages_model.dart';
import 'emulator_touch_model.dart';

class EmulatorScreenRepositoryImpl implements EmulatorScreenRepository {
  const EmulatorScreenRepositoryImpl(
    this.connectionDatasource,
    this.controlDatasource,
    this.host, {
    this.messages = const EmulatorMessagesModel(),
    this.keyNamesByButton = const {
      AndroidNavigationButtonEnum.back: 'GoBack',
      AndroidNavigationButtonEnum.home: 'GoHome',
      AndroidNavigationButtonEnum.recentApps: 'AppSwitch',
    },
  });

  final EmulatorConnectionDatasource connectionDatasource;
  final EmulatorControlDatasource controlDatasource;
  final HostPlatformDatasource host;
  final EmulatorMessagesModel messages;

  final Map<AndroidNavigationButtonEnum, String> keyNamesByButton;

  @override
  Future<Result<Stream<EmulatorFrameEntity>>> watchScreen(
    String deviceName, {
    required int largestWidth,
    required int largestHeight,
  }) async {
    try {
      final isRunningOnLinux = host.platform == HostPlatformEnum.linux;

      if (isRunningOnLinux == false) {
        return Result.failure(
          UnsupportedPlatformFailure('emulator screen', StackTrace.current),
        );
      }

      final connection = await connectionDatasource.findConnection(
        deviceName,
      );

      if (connection == null) {
        return Result.failure(
          EmulatorNotRunningFailure(deviceName, StackTrace.current),
        );
      }

      return Result.success(
        controlDatasource.streamFrames(
          connection,
          largestWidth: largestWidth,
          largestHeight: largestHeight,
        ),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Result<void> sendTouches(
    String deviceName,
    List<ScreenTouchEntity> touches,
    EmulatorScreenRotationEnum rotation,
  ) {
    try {
      final connection = controlDatasource.connectionOf(deviceName);

      if (connection == null) {
        return Result.failure(
          EmulatorNotRunningFailure(deviceName, StackTrace.current),
        );
      }

      final touchModel = EmulatorTouchModel(
        deviceWidth: connection.deviceWidth,
        deviceHeight: connection.deviceHeight,
      );

      controlDatasource.sendInputEvent(
        deviceName,
        messages.touchInputEvent([
          for (final touch in touches) touchModel.touchPointOf(touch, rotation),
        ]),
      );

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Result<void> pressNavigationButton(
    String deviceName,
    AndroidNavigationButtonEnum button,
  ) {
    try {
      controlDatasource.sendInputEvent(
        deviceName,
        messages.keyPressInputEvent(
          keyNamesByButton[button] ?? '',
        ),
      );

      return const Result.success();
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> closeScreen(String deviceName) async {
    try {
      return Result.success(
        await controlDatasource.close(
          deviceName,
        ),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
