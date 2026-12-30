import 'package:flutter/widgets.dart';

/// Turns a [RadialGradient] with a radius of 1 into an oval as in CSS, [rx]
/// wide and [ry] high as shares of the box, round the point [cx], [cy].
class FrostedEllipse extends GradientTransform {
  /// An oval of [rx] and [ry].
  const FrostedEllipse({
    required this.rx,
    required this.ry,
    required this.cx,
    required this.cy,
  });

  /// Its reach to the sides, as a share of the width.
  final double rx;

  /// Its reach up and down, as a share of the height.
  final double ry;

  /// Its middle, as a share of the width.
  final double cx;

  /// Its middle, as a share of the height.
  final double cy;

  /// Its middle as an [Alignment], for the `center` of the gradient.
  Alignment get center => Alignment(cx * 2 - 1, cy * 2 - 1);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final r = bounds.shortestSide;
    if (r <= 0) return Matrix4.identity();
    final x = bounds.left + bounds.width * cx;
    final y = bounds.top + bounds.height * cy;
    return Matrix4.translationValues(x, y, 0)
      ..multiply(
        Matrix4.diagonal3Values(
          rx * bounds.width / r,
          ry * bounds.height / r,
          1,
        ),
      )
      ..multiply(Matrix4.translationValues(-x, -y, 0));
  }
}
