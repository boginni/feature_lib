import 'screen_point_entity.dart';

class KeyFingerEntity {
  const KeyFingerEntity({
    required this.fingerId,
    required this.keyId,
    required this.keyLabel,
    required this.point,
  });

  final int fingerId;
  final int keyId;
  final String keyLabel;
  final ScreenPointEntity point;
}
