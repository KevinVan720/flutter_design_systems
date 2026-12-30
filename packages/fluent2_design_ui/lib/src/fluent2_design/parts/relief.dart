// How Fluent 2's parts read an app's relief: a style's `shadows` as given,
// else its `depth` as a multiple of the part's own elevation.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawBoxDecoration;

import '../styled.dart';
import '../theme.dart';

/// The shadows a part whose own elevation is [own] casts under [look]: the
/// style's `shadows` as given (they win); else [own] at the style's
/// `depth` (0 flat, 1 Fluent's own, 2 twice as deep); else [own].
List<BoxShadow>? fluent2Shadows(Fluent2StyleOf look, List<BoxShadow>? own) {
  final given = look.shadows;
  if (given != null) return given;
  final depth = look.depth;
  if (depth == null || own == null) return own;
  if (depth <= 0) return const [];
  return [for (final s in own) s.scale(depth)];
}

/// The colour of the line round what floats over the page (a menu, a list, a
/// popover, a toast) and casts [shadows]: a hairline in the dark, and in light
/// mode none, as the shadow sets it apart. Without a shadow
/// ([Fluent2Shadows.flat]) it is a field's line there: nothing else would show
/// where the surface ends.
Color fluent2FloatingLine(Fluent2ThemeData t, List<BoxShadow>? shadows) =>
    t.isDark
    ? t.colors.neutralStroke2
    : shadows == null || shadows.isEmpty
    ? t.colors.neutralStroke1
    : t.colors.transparentStroke;

/// [child] over [shadows] cast in [radius]; [child] alone when there are
/// none.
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
