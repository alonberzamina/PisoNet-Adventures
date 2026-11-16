/// Pure geometry used by the New Court SUMMON camera.
///
/// Keeping this calculation outside the widget makes phone-landscape framing
/// executable in tests instead of relying on source-string contracts.
abstract final class SummonCameraFraming {
  static double? targetTranslationX({
    required double viewportWidth,
    required double contentWidth,
    required double homeCenterX,
    required double zoom,
    double sideMargin=10,
  }){
    if(viewportWidth<=0 || contentWidth<=0 || homeCenterX<0 || zoom<=0){
      return null;
    }
    if(contentWidth<=viewportWidth-sideMargin*2)return null;
    final minimum=viewportWidth-sideMargin-contentWidth;
    final maximum=sideMargin;
    final centered=viewportWidth/2-homeCenterX*zoom;
    return centered.clamp(minimum,maximum).toDouble();
  }
}
