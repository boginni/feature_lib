import 'package:test/test.dart';
import 'package:feature_android_emulator/src/data/emulator_connection_datasource.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platform_io/platform_io.dart';

class MockFileSystemDatasource extends Mock implements FileSystemDatasource {}

class MockHostPlatformDatasource extends Mock
    implements HostPlatformDatasource {}

void main() {
  late MockFileSystemDatasource files;
  late EmulatorConnectionDatasource datasource;

  setUp(() {
    files = MockFileSystemDatasource();

    final host = MockHostPlatformDatasource();

    datasource = EmulatorConnectionDatasource(files, host);

    when(() => host.environment).thenReturn({'XDG_RUNTIME_DIR': '/run/user'});
    when(() => files.join(any(), any())).thenAnswer(
      (invocation) =>
          '${invocation.positionalArguments[0]}/${invocation.positionalArguments[1]}',
    );
    when(() => files.folderExists('/run/user/avd/running')).thenReturn(true);
    when(() => files.listFolder('/run/user/avd/running')).thenReturn([
      '/run/user/avd/running/pid_1.ini',
      '/run/user/avd/running/pid_2.ini',
    ]);
    when(() => files.readString('/run/user/avd/running/pid_1.ini')).thenAnswer(
      (_) async => 'avd.id=Other\ngrpc.port=8556\ngrpc.token=other\n',
    );
    when(() => files.readString('/run/user/avd/running/pid_2.ini')).thenAnswer(
      (_) async =>
          'avd.id=Pixel_6\navd.dir=/avd/Pixel_6.avd\ngrpc.port=8554\ngrpc.token=secret\n',
    );
    when(() => files.readString('/avd/Pixel_6.avd/config.ini')).thenAnswer(
      (_) async => 'hw.lcd.width = 1080\nhw.lcd.height = 2400\n',
    );
  });

  test(
    'given two running emulators when finding one then its port, token and size are read',
    () async {
      final connection = await datasource.findConnection('Pixel_6');

      expect(connection?.grpcPort, 8554);
      expect(connection?.token, 'secret');
      expect(connection?.deviceWidth, 1080);
      expect(connection?.deviceHeight, 2400);
    },
  );

  test(
    'given an emulator that is not running when finding it then there is no connection',
    () async {
      expect(await datasource.findConnection('Pixel_9'), isNull);
    },
  );
}
