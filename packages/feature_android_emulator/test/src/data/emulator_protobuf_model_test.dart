import 'package:test/test.dart';
import 'package:feature_android_emulator/src/data/emulator_protobuf_model.dart';

void main() {
  test(
    'given a number above 127 when encoded as a varint then it takes two bytes',
    () {
      expect(EmulatorProtobufModel.varint(300), [0xac, 0x02]);
    },
  );

  test(
    'given a message with a number and a nested message when read back then both fields are found',
    () {
      final messageBytes = [
        ...EmulatorProtobufModel.numberField(1, 1200),
        ...EmulatorProtobufModel.messageField(
          2,
          EmulatorProtobufModel.numberField(1, 3),
        ),
      ];

      final message = EmulatorProtobufModel.fromBytes(messageBytes);

      expect(message.numberAt(1), 1200);
      expect(
        EmulatorProtobufModel.fromBytes(message.bytesAt(2)).numberAt(1),
        3,
      );
    },
  );

  test(
    'given a field that is not in the message when read then it is zero',
    () {
      final message = EmulatorProtobufModel.fromBytes(
        EmulatorProtobufModel.numberField(1, 5),
      );

      expect(message.numberAt(7), 0);
      expect(message.bytesAt(7), isEmpty);
    },
  );
}
