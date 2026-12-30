/// The surface of a field under the mouse.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// [well] with the mouse over it: a little darker in light mode and a little
/// lighter in dark mode.
ClaySurfaceDecoration clayPointedWell(
  ClayColors c,
  ClaySurfaceDecoration well,
) => well.focus > 0
    ? well
    : c.brightness == Brightness.dark
    ? well.copyWith(
        color: Color.lerp(well.color, c.risen, 0.16),
        lightOpacity: math.min(1, well.lightOpacity * 3),
      )
    : well.copyWith(
        color: Color.lerp(well.color, well.shade, 0.07),
        shadeOpacity: math.min(1, well.shadeOpacity * 2),
        lightOpacity: math.min(1, well.lightOpacity * 1.3),
      );

/// Calls [builder] again when the mouse moves onto it or away from it.
class ClayPointer extends StatefulWidget {
  /// A builder that knows whether the mouse is over it.
  const ClayPointer({super.key, required this.builder});

  /// Builds the content, with whether the mouse is over it.
  final Widget Function(BuildContext context, bool pointed) builder;

  @override
  State<ClayPointer> createState() => _ClayPointerState();
}

class _ClayPointerState extends State<ClayPointer> {
  bool _pointed = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    // The parts inside keep their own cursors and pointers.
    opaque: false,
    onEnter: (_) => setState(() => _pointed = true),
    onExit: (_) => setState(() => _pointed = false),
    child: widget.builder(context, _pointed),
  );
}

/// The surface of a field, which changes a little while the mouse is over it.
class ClayPointedWell extends StatefulWidget {
  /// A surface with [child].
  const ClayPointedWell({
    super.key,
    required this.decoration,
    this.enabled = true,
    this.child,
  });

  /// How it is drawn without the mouse.
  final ClaySurfaceDecoration decoration;

  /// Whether it changes under the mouse; false for a disabled field.
  final bool enabled;

  /// The content.
  final Widget? child;

  @override
  State<ClayPointedWell> createState() => _ClayPointedWellState();
}

class _ClayPointedWellState extends State<ClayPointedWell> {
  @override
  Widget build(BuildContext context) => ClayPointer(
    builder: (context, pointed) => AnimatedClaySurface(
      decoration: pointed && widget.enabled
          ? clayPointedWell(ClayTheme.of(context).colors, widget.decoration)
          : widget.decoration,
      child: widget.child,
    ),
  );
}
