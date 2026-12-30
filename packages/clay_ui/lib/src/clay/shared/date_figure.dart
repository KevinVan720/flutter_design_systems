import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// A part of a date or a time, on the clay of [decoration] while it takes the
/// typing. The clay is narrow beside the figures, so that they stand together,
/// "8:30", and no colon is under it. Not exported.
class ClayDateFigure extends StatelessWidget {
  /// The part [child].
  const ClayDateFigure({
    super.key,
    required this.enabled,
    required this.height,
    required this.pill,
    required this.decoration,
    required this.child,
  });

  /// Whether a press goes to it.
  final bool enabled;

  /// How high it is to press.
  final double height;

  /// How high its clay is.
  final double pill;

  /// Its clay.
  final ClaySurfaceDecoration decoration;

  /// Its figures.
  final Widget child;

  /// The clay beside the figures.
  static const double room = ClaySpacing.tight;

  /// Where a well's parts begin, so that the first figure stands where a text
  /// field's words do.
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
