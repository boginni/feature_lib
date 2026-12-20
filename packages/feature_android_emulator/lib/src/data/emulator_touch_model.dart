import '../domain/entities/emulator_screen_rotation_enum.dart';
import '../domain/entities/screen_touch_entity.dart';
import 'emulator_messages_model.dart';

/// A [ScreenTouchEntity] placed on the device held upright.
///
/// MEASURED: the emulator takes touches in the upright device's pixels,
/// while frames come turned by [EmulatorScreenRotationEnum]; checked with
/// Android's pointer location on a landscape game.
class EmulatorTouchModel {
  const EmulatorTouchModel({
    required this.deviceWidth,
    required this.deviceHeight,
    this.pressureWhileTouching = 1024,
  });

  final int deviceWidth;
  final int deviceHeight;
  final int pressureWhileTouching;

  EmulatorTouchPointModel touchPointOf(
    ScreenTouchEntity touch,
    EmulatorScreenRotationEnum rotation,
  ) {
    final across = touch.shareOfWidthFromLeft.clamp(0.0, 1.0);
    final down = touch.shareOfHeightFromTop.clamp(0.0, 1.0);
    final uprightAcross = switch (rotation) {
      EmulatorScreenRotationEnum.portrait => across,
      EmulatorScreenRotationEnum.landscape => 1 - down,
      EmulatorScreenRotationEnum.reversePortrait => 1 - across,
      EmulatorScreenRotationEnum.reverseLandscape => down,
    };

    final uprightDown = switch (rotation) {
      EmulatorScreenRotationEnum.portrait => down,
      EmulatorScreenRotationEnum.landscape => across,
      EmulatorScreenRotationEnum.reversePortrait => 1 - down,
      EmulatorScreenRotationEnum.reverseLandscape => 1 - across,
    };

    return EmulatorTouchPointModel(
      x: (uprightAcross * (deviceWidth - 1)).round(),
      y: (uprightDown * (deviceHeight - 1)).round(),
      fingerId: touch.fingerId,
      pressure: touch.isTouching ? pressureWhileTouching : 0,
    );
  }
}
