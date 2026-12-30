// How Fluent 2's parts read an app's relief: a style's `shadows` as given,
// else its `depth` as a multiple of the part's own elevation.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../styled.dart';
import '../theme.dart';

/// A component's shadows: the style's `shadows`, or else [own] times the
/// style's `depth` (0 is flat, 1 as it is).
List<BoxShadow>? fluent2Shadows(Fluent2StyleOf look, List<BoxShadow>? own) {
  final given = look.shadows;
  if (given != null) return given;
  final depth = look.depth;
  if (depth == null || own == null) return own;
  if (depth <= 0) return const [];
  return [for (final s in own) s.scale(depth)];
}

/// The border colour of a floating surface with [shadows]: none in light mode,
/// as the shadow is enough, and a thin line in dark mode or without a shadow.
Color fluent2FloatingLine(Fluent2ThemeData t, List<BoxShadow>? shadows) =>
    t.isDark
    ? t.colors.neutralStroke2
    : shadows == null || shadows.isEmpty
    ? t.colors.neutralStroke1
    : t.colors.transparentStroke;

/// [child] with [shadows] and the corners [radius].
Widget fluent2Cast(
  List<BoxShadow>? shadows,
  BorderRadiusGeometry radius,
  Widget child,
) => shadows == null || shadows.isEmpty
    ? child
    : DecoratedBox(
        decoration: RawBoxDecoration(borderRadius: radius, boxShadow: shadows),
        child: child,
      );
