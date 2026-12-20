class EmulatorConnectionModel {
  const EmulatorConnectionModel({
    required this.deviceName,
    required this.grpcPort,
    required this.token,
    required this.deviceWidth,
    required this.deviceHeight,
  });

  final String deviceName;
  final int grpcPort;
  final String token;
  final int deviceWidth;
  final int deviceHeight;

  static Map<String, String> readIniLines(String iniText) {
    final valuesByKey = <String, String>{};

    for (final line in iniText.split('\n')) {
      final equalsIndex = line.indexOf('=');

      if (equalsIndex > 0) {
        valuesByKey[line.substring(0, equalsIndex).trim()] = line
            .substring(equalsIndex + 1)
            .trim();
      }
    }

    return valuesByKey;
  }
}
