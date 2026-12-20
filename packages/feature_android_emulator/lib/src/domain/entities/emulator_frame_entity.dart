import 'dart:typed_data';

import 'emulator_screen_rotation_enum.dart';

class EmulatorFrameEntity {
  const EmulatorFrameEntity({
    required this.width,
    required this.height,
    required this.rgbaPixels,
    required this.rotation,
  });

  final int width;
  final int height;
  final Uint8List rgbaPixels;
  final EmulatorScreenRotationEnum rotation;
}
