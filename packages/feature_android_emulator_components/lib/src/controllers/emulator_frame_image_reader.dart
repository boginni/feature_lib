import 'dart:async';
import 'dart:ui' as ui;

import 'package:feature_android_emulator/feature_android_emulator.dart';

class EmulatorFrameImageReader {
  const EmulatorFrameImageReader();

  Future<ui.Image> read(EmulatorFrameEntity frame) {
    final decodedImage = Completer<ui.Image>();

    ui.decodeImageFromPixels(
      frame.rgbaPixels,
      frame.width,
      frame.height,
      ui.PixelFormat.rgba8888,
      decodedImage.complete,
    );

    return decodedImage.future;
  }
}
