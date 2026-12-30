import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// A piece of a date or a time in a field, such as the hour, with a surface
/// behind it while it has the focus. Not exported.
class ClayDateFigure extends StatelessWidget {
  /// A piece with [child].
  const ClayDateFigure({
    super.key,
    required this.enabled,
    required this.height,
    required this.pill,
    required this.decoration,
    required this.child,
  });

  /// Whether it can be pressed.
  final bool enabled;

  /// The height of the area that can be pressed.
  final double height;

  /// The height of its surface.
  final double pill;

  /// How its surface is drawn.
  final ClaySurfaceDecoration decoration;

  /// The digits.
  final Widget child;

  /// The space beside the digits.
  static const double room = ClaySpacing.tight;

  /// Where the pieces of a field begin, so that the digits are in line with the
  /// text of other fields.
  static const double start = ClaySpacing.regular - room;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
    child: SizedBox(
      height: height,
      child: Center(
        widthFactor: 1,
        child: SizedBox(
          height: pill,
          child: AnimatedClaySurface(
            decoration: decoration,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: room),
              child: Center(widthFactor: 1, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}
