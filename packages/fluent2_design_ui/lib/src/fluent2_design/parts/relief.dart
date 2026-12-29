// How Fluent 2's parts read an app's relief: a style's `shadows` as given,
// else its `depth` as a multiple of the part's own elevation.
import 'package:flutter/widgets.dart';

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

/// The line round what lies over the page (a list, a menu, a tip, a popover)
/// casting [shadows]: none in light mode, where the shadow is its edge, and
/// `neutralStroke2` in dark. Without a shadow it is a field's own,
/// `neutralStroke1`, or nothing would part it from the page.
Color fluent2FloatStroke(Fluent2ThemeData t, List<BoxShadow>? shadows) =>
    shadows == null || shadows.isEmpty
    ? t.colors.neutralStroke1
    : t.isDark
    ? t.colors.neutralStroke2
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
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadows),
        child: child,
      );
