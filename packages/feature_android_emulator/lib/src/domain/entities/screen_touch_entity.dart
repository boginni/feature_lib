class ScreenTouchEntity {
  const ScreenTouchEntity({
    required this.fingerId,
    required this.shareOfWidthFromLeft,
    required this.shareOfHeightFromTop,
    required this.isTouching,
  });

  final int fingerId;
  final double shareOfWidthFromLeft;
  final double shareOfHeightFromTop;
  final bool isTouching;
}
