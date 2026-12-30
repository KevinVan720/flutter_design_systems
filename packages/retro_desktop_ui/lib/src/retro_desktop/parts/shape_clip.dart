import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../shapes.dart';

/// Cuts [child] to [shape]. Square corners are cut on whole pixels, which is
/// faster in a browser.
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
