import 'package:platform_io/platform_io.dart';

import 'emulator_connection_model.dart';

class EmulatorConnectionDatasource {
  const EmulatorConnectionDatasource(this.files, this.host);

  final FileSystemDatasource files;
  final HostPlatformDatasource host;

  /// Finds how to reach the running [deviceName], or null when off.
  ///
  /// QUIRK: every running emulator writes `avd/running/pid_<pid>.ini` in
  /// `XDG_RUNTIME_DIR`, holding its gRPC port and access token.
  Future<EmulatorConnectionModel?> findConnection(String deviceName) async {
    final runtimeFolder = host.environment['XDG_RUNTIME_DIR'];

    if (runtimeFolder == null) {
      return null;
    }

    final runningFolder = files.join(
      files.join(runtimeFolder, 'avd'),
      'running',
    );

    if (files.folderExists(runningFolder) == false) {
      return null;
    }

    final iniPaths = files
        .listFolder(runningFolder)
        .where((path) => path.endsWith('.ini'));

    for (final iniPath in iniPaths) {
      final emulatorValues = EmulatorConnectionModel.readIniLines(
        await files.readString(iniPath),
      );
      final isThisDevice = emulatorValues['avd.id'] == deviceName;
      final grpcPort = int.tryParse(emulatorValues['grpc.port'] ?? '');
      final token = emulatorValues['grpc.token'];
      final avdFolder = emulatorValues['avd.dir'];

      if (isThisDevice == false || grpcPort == null) {
        continue;
      }

      if (token != null && avdFolder != null) {
        final configValues = EmulatorConnectionModel.readIniLines(
          await files.readString(files.join(avdFolder, 'config.ini')),
        );

        return EmulatorConnectionModel(
          deviceName: deviceName,
          grpcPort: grpcPort,
          token: token,
          deviceWidth: int.tryParse(configValues['hw.lcd.width'] ?? '') ?? 1080,
          deviceHeight:
              int.tryParse(configValues['hw.lcd.height'] ?? '') ?? 1920,
        );
      }
    }

    return null;
  }
}
