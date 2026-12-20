import 'dart:async';

import 'package:grpc/grpc_or_grpcweb.dart';

import 'emulator_connection_model.dart';

class EmulatorScreensStore {
  final Map<String, EmulatorConnectionModel> connectionsByDeviceName = {};
  final Map<String, GrpcOrGrpcWebClientChannel> channelsByDeviceName = {};
  final Map<String, StreamController<List<int>>> inputEventsByDeviceName = {};
}
