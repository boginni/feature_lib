import 'package:test/test.dart';
import 'package:feature_android_emulator/src/domain/entities/emulator_screen_rotation_enum.dart';
import 'package:feature_android_emulator/src/domain/entities/screen_touch_entity.dart';
import 'package:feature_android_emulator/src/data/emulator_touch_model.dart';

void main() {
  const touchModel = EmulatorTouchModel(deviceWidth: 1001, deviceHeight: 2001);
  const touch = ScreenTouchEntity(
    fingerId: 3,
    shareOfWidthFromLeft: 0.2,
    shareOfHeightFromTop: 0.3,
    isTouching: true,
  );

  test(
    'given an upright frame when touched then the point is the same share of the device',
    () {
      final point = touchModel.touchPointOf(
        touch,
        EmulatorScreenRotationEnum.portrait,
      );

      expect([point.x, point.y], [200, 600]);
      expect(point.fingerId, 3);
      expect(point.pressure, greaterThan(0));
    },
  );

  test(
    'given a frame turned upside down when touched then both sides are flipped',
    () {
      final point = touchModel.touchPointOf(
        touch,
        EmulatorScreenRotationEnum.reversePortrait,
      );

      expect([point.x, point.y], [800, 1400]);
    },
  );

  test(
    'given a reverse landscape frame when touched then the point is turned back upright',
    () {
      final point = touchModel.touchPointOf(
        touch,
        EmulatorScreenRotationEnum.reverseLandscape,
      );

      expect([point.x, point.y], [300, 1600]);
    },
  );

  test(
    'given a finger lifted when touched then the pressure is zero',
    () {
      const liftedTouch = ScreenTouchEntity(
        fingerId: 3,
        shareOfWidthFromLeft: 0.2,
        shareOfHeightFromTop: 0.3,
        isTouching: false,
      );

      final point = touchModel.touchPointOf(
        liftedTouch,
        EmulatorScreenRotationEnum.portrait,
      );

      expect(point.pressure, 0);
    },
  );
}
