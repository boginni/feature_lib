import 'dart:convert';

import '../domain/entities/emulator_frame_entity.dart';
import '../domain/entities/emulator_screen_rotation_enum.dart';
import 'emulator_protobuf_model.dart';

class EmulatorMessagesModel {
  const EmulatorMessagesModel({
    this.rgbaImageFormat = 1,
    this.keyPressEventType = 2,
  });

  final int rgbaImageFormat;
  final int keyPressEventType;

  List<int> imageFormatRequest({
    required int largestWidth,
    required int largestHeight,
  }) => [
    ...EmulatorProtobufModel.numberField(1, rgbaImageFormat),
    ...EmulatorProtobufModel.numberField(3, largestWidth),
    ...EmulatorProtobufModel.numberField(4, largestHeight),
  ];

  EmulatorFrameEntity frameFromImage(List<int> imageBytes) {
    final image = EmulatorProtobufModel.fromBytes(imageBytes);
    final imageFormat = EmulatorProtobufModel.fromBytes(image.bytesAt(1));
    final rotation = EmulatorProtobufModel.fromBytes(imageFormat.bytesAt(2));
    final rotationIndex = rotation.numberAt(1);
    final isKnownRotation =
        rotationIndex < EmulatorScreenRotationEnum.values.length;

    return EmulatorFrameEntity(
      width: imageFormat.numberAt(3),
      height: imageFormat.numberAt(4),
      rgbaPixels: image.bytesAt(4),
      rotation: isKnownRotation
          ? EmulatorScreenRotationEnum.values[rotationIndex]
          : EmulatorScreenRotationEnum.portrait,
    );
  }

  List<int> touchInputEvent(List<EmulatorTouchPointModel> touchPoints) {
    final touchEvent = [
      for (final touchPoint in touchPoints)
        ...EmulatorProtobufModel.messageField(1, [
          ...EmulatorProtobufModel.numberField(1, touchPoint.x),
          ...EmulatorProtobufModel.numberField(2, touchPoint.y),
          ...EmulatorProtobufModel.numberField(3, touchPoint.fingerId),
          ...EmulatorProtobufModel.numberField(4, touchPoint.pressure),
        ]),
    ];

    return EmulatorProtobufModel.messageField(2, touchEvent);
  }

  List<int> keyPressInputEvent(String keyName) =>
      EmulatorProtobufModel.messageField(1, [
        ...EmulatorProtobufModel.numberField(2, keyPressEventType),
        ...EmulatorProtobufModel.messageField(4, utf8.encode(keyName)),
      ]);
}

class EmulatorTouchPointModel {
  const EmulatorTouchPointModel({
    required this.x,
    required this.y,
    required this.fingerId,
    required this.pressure,
  });

  final int x;
  final int y;
  final int fingerId;
  final int pressure;
}
