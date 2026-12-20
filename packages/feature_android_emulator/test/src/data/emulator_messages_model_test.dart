import 'dart:convert';

import 'package:test/test.dart';
import 'package:feature_android_emulator/src/domain/entities/emulator_screen_rotation_enum.dart';
import 'package:feature_android_emulator/src/data/emulator_messages_model.dart';
import 'package:feature_android_emulator/src/data/emulator_protobuf_model.dart';

void main() {
  const messages = EmulatorMessagesModel();

  test(
    'given an image turned to landscape when read then its size, pixels and rotation are kept',
    () {
      final imageBytes = EmulatorProtobufModel.messageField(1, [
        ...EmulatorProtobufModel.numberField(1, 1),
        ...EmulatorProtobufModel.messageField(
          2,
          EmulatorProtobufModel.numberField(1, 1),
        ),
        ...EmulatorProtobufModel.numberField(3, 2),
        ...EmulatorProtobufModel.numberField(4, 1),
      ]);
      final pixelBytes = EmulatorProtobufModel.messageField(4, [
        1, 2, 3, 4, 5, 6, 7, 8, //
      ]);

      final frame = messages.frameFromImage([...imageBytes, ...pixelBytes]);

      expect(frame.width, 2);
      expect(frame.height, 1);
      expect(frame.rgbaPixels, [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(frame.rotation, EmulatorScreenRotationEnum.landscape);
    },
  );

  test(
    'given the home key when sent then its name goes in the key field',
    () {
      final inputEvent = EmulatorProtobufModel.fromBytes(
        messages.keyPressInputEvent('GoHome'),
      );
      final keyEvent = EmulatorProtobufModel.fromBytes(inputEvent.bytesAt(1));

      expect(keyEvent.numberAt(2), messages.keyPressEventType);
      expect(utf8.decode(keyEvent.bytesAt(4)), 'GoHome');
    },
  );
}
