import 'dart:async';

import 'package:grpc/grpc_or_grpcweb.dart';
import 'package:grpc/service_api.dart';

import '../domain/entities/emulator_frame_entity.dart';
import 'emulator_connection_model.dart';
import 'emulator_messages_model.dart';
import 'emulator_screens_store.dart';

class EmulatorControlDatasource {
  const EmulatorControlDatasource(
    this.store, {
    this.messages = const EmulatorMessagesModel(),
    this.servicePath = '/android.emulation.control.EmulatorController',
  });

  final EmulatorScreensStore store;
  final EmulatorMessagesModel messages;
  final String servicePath;

  EmulatorConnectionModel? connectionOf(String deviceName) =>
      store.connectionsByDeviceName[deviceName];

  Stream<EmulatorFrameEntity> streamFrames(
    EmulatorConnectionModel connection, {
    required int largestWidth,
    required int largestHeight,
  }) {
    final client = _EmulatorGrpcClientModel(_openChannel(connection));
    final frameMethod = ClientMethod<List<int>, List<int>>(
      '$servicePath/streamScreenshot',
      (requestBytes) => requestBytes,
      (responseBytes) => responseBytes,
    );

    return client
        .$createStreamingCall(
          frameMethod,
          Stream.value(
            messages.imageFormatRequest(
              largestWidth: largestWidth,
              largestHeight: largestHeight,
            ),
          ),
          options: _callOptionsOf(connection),
        )
        .map(messages.frameFromImage);
  }

  /// Sends [inputEventBytes] on one stream per device, so events keep order.
  void sendInputEvent(String deviceName, List<int> inputEventBytes) {
    final connection = store.connectionsByDeviceName[deviceName];

    if (connection == null) {
      return;
    }

    final inputEvents = store.inputEventsByDeviceName.putIfAbsent(
      deviceName,
      () => _openInputStream(connection),
    );

    inputEvents.add(inputEventBytes);
  }

  Future<void> close(String deviceName) async {
    await store.inputEventsByDeviceName.remove(deviceName)?.close();
    await store.channelsByDeviceName.remove(deviceName)?.shutdown();
    store.connectionsByDeviceName.remove(deviceName);
  }

  GrpcOrGrpcWebClientChannel _openChannel(EmulatorConnectionModel connection) {
    store.connectionsByDeviceName[connection.deviceName] = connection;

    return store.channelsByDeviceName.putIfAbsent(
      connection.deviceName,
      () => GrpcOrGrpcWebClientChannel.toSingleEndpoint(
        host: 'localhost',
        port: connection.grpcPort,
        transportSecure: false,
      ),
    );
  }

  StreamController<List<int>> _openInputStream(
    EmulatorConnectionModel connection,
  ) {
    final inputEvents = StreamController<List<int>>();
    final client = _EmulatorGrpcClientModel(_openChannel(connection));
    final inputMethod = ClientMethod<List<int>, List<int>>(
      '$servicePath/streamInputEvent',
      (requestBytes) => requestBytes,
      (responseBytes) => responseBytes,
    );

    client
        .$createStreamingCall(
          inputMethod,
          inputEvents.stream,
          options: _callOptionsOf(connection),
        )
        .drain<void>()
        .ignore();

    return inputEvents;
  }

  CallOptions _callOptionsOf(EmulatorConnectionModel connection) =>
      CallOptions(metadata: {'authorization': 'Bearer ${connection.token}'});
}

class _EmulatorGrpcClientModel extends Client {
  _EmulatorGrpcClientModel(super.channel);
}
