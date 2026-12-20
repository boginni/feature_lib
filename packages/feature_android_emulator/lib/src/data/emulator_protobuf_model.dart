import 'dart:typed_data';

import 'emulator_messages_model.dart';

/// A protobuf message, encoded by hand for [EmulatorMessagesModel].
///
/// QUIRK: generating code from the emulator's `.proto` files needs `protoc`;
/// the screen only needs a handful of fields, so they are encoded here.
class EmulatorProtobufModel {
  const EmulatorProtobufModel(this.valuesByFieldNumber);

  final Map<int, List<Object>> valuesByFieldNumber;

  static const varintWireType = 0;
  static const lengthDelimitedWireType = 2;

  factory EmulatorProtobufModel.fromBytes(List<int> messageBytes) {
    final valuesByFieldNumber = <int, List<Object>>{};
    var readIndex = 0;

    int readVarint() {
      var decodedNumber = 0;
      var shift = 0;

      while (true) {
        final byte = messageBytes[readIndex];

        readIndex = readIndex + 1;
        decodedNumber = decodedNumber | ((byte & 0x7f) << shift);

        if (byte < 0x80) {
          return decodedNumber;
        }

        shift = shift + 7;
      }
    }

    while (readIndex < messageBytes.length) {
      final fieldKey = readVarint();
      final fieldNumber = fieldKey >> 3;
      final wireType = fieldKey & 7;
      final fieldValues = valuesByFieldNumber.putIfAbsent(
        fieldNumber,
        () => [],
      );

      switch (wireType) {
        case varintWireType:
          fieldValues.add(readVarint());
        case lengthDelimitedWireType:
          final length = readVarint();

          fieldValues.add(
            Uint8List.sublistView(
              Uint8List.fromList(messageBytes),
              readIndex,
              readIndex + length,
            ),
          );
          readIndex = readIndex + length;
        case 1:
          readIndex = readIndex + 8;
        case 5:
          readIndex = readIndex + 4;
        default:
          throw FormatException('Unknown protobuf wire type $wireType');
      }
    }

    return EmulatorProtobufModel(valuesByFieldNumber);
  }

  int numberAt(int fieldNumber) =>
      valuesByFieldNumber[fieldNumber]?.whereType<int>().firstOrNull ?? 0;

  Uint8List bytesAt(int fieldNumber) =>
      valuesByFieldNumber[fieldNumber]?.whereType<Uint8List>().firstOrNull ??
      Uint8List(0);

  static List<int> varint(int numberToEncode) {
    final encodedBytes = <int>[];
    var remaining = numberToEncode;

    while (remaining >= 0x80) {
      encodedBytes.add((remaining & 0x7f) | 0x80);
      remaining = remaining >> 7;
    }

    encodedBytes.add(remaining);

    return encodedBytes;
  }

  static List<int> numberField(int fieldNumber, int numberToEncode) => [
    ...varint(fieldNumber << 3 | varintWireType),
    ...varint(numberToEncode),
  ];

  static List<int> messageField(int fieldNumber, List<int> messageBytes) => [
    ...varint(fieldNumber << 3 | lengthDelimitedWireType),
    ...varint(messageBytes.length),
    ...messageBytes,
  ];
}
