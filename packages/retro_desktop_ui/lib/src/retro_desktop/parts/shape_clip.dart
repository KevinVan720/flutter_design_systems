import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../shapes.dart';

/// Cuts [child] to [shape], the outline inside a face's rim or round a picture.
/// Not exported.
///
/// With square corners the cut lies on whole device pixels, as the face round it
/// is drawn. A soft edge between two pixels shows nothing there, but in a
/// browser everything under it, words, boxes and circles, needs a program of
/// its own once the part is also cut off by its list's edge, and the first swipe
/// waits for them.
class RetroDesktopShapeClip extends StatelessWidget {
  /// Cuts [child] to [shape].
  const RetroDesktopShapeClip({
    super.key,
    required this.shape,
    required this.child,
  });

  /// The outline.
  final OutlinedBorder shape;

  /// What is cut.
  final Widget child;

  bool get _square => switch (shape) {
    final RetroDesktopBorder border => border.cut == 0 && _zero(border.cuts),
    final RoundedRectangleBorder border => _zero(border.borderRadius),
    _ => false,
  };

  static bool _zero(BorderRadiusGeometry corners) =>
      corners == BorderRadius.zero || corners == BorderRadiusDirectional.zero;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: ShapeBorderClipper(
      shape: shape,
      textDirection: Directionality.maybeOf(context),
    ),
    clipBehavior: _square ? Clip.hardEdge : Clip.antiAlias,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<OutlinedBorder>('shape', shape));
  }
}
