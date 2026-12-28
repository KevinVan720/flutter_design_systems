// Each signature option of Clay's on a handful of parts, by day and by night.
library;

import 'dart:math' as math;

import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Option = ({
  String id,
  ClayThemeData Function(ClayThemeData theme) apply,
});

RawShapeScheme _scheme(ClayThemeData t, {double? depth, double? scale}) {
  final s = t.shapeScheme;
  final k = scale ?? 1;
  return s.copyWith(
    depth: depth ?? s.depth,
    corners: s.corners.copyWith(
      extraSmall: s.corners.extraSmall * k,
      small: s.corners.small * k,
      medium: s.corners.medium * k,
      large: s.corners.large * k,
      extraLarge: s.corners.extraLarge * k,
    ),
  );
}

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  (
    id: 'depth_0_5',
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, depth: 0.5)),
  ),
  (
    id: 'depth_1_6',
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, depth: 1.6)),
  ),
  (
    id: 'corners_square',
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, scale: 0)),
  ),
  (
    id: 'corners_1_5',
    apply: (t) => t.copyWith(shapeScheme: _scheme(t, scale: 1.5)),
  ),
  (
    id: 'relief_strong',
    apply: (t) => t.copyWith(
      relief: const ClayRelief(light: 1.4, shade: 1.6, shadow: 1.5),
    ),
  ),
  (
    id: 'relief_crisp',
    apply: (t) => t.copyWith(relief: const ClayRelief(softness: 0.5)),
  ),
  (
    id: 'relief_soft',
    apply: (t) => t.copyWith(relief: const ClayRelief(softness: 1.6)),
  ),
  (
    id: 'relief_seam',
    apply: (t) =>
        t.copyWith(relief: const ClayRelief(softness: 1.6, edgeSoftness: 0)),
  ),
  (id: 'sheen_matte', apply: (t) => t.copyWith(sheen: ClaySheen.matte)),
  (id: 'sheen_gloss', apply: (t) => t.copyWith(sheen: ClaySheen.gloss)),
  (
    id: 'sheen_gloss_strong',
    apply: (t) => t.copyWith(
      sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 1),
    ),
  ),
  (
    id: 'shadow_neutral',
    apply: (t) => t.copyWith(shadowTint: ClayShadowTint.neutral),
  ),
  (
    id: 'shadow_colour',
    apply: (t) =>
        t.copyWith(shadowTint: ClayShadowTint.color(t.colors.accentText)),
  ),
  for (final (name, light) in [
    ('top', ClayLight.top),
    ('topEnd', ClayLight.topEnd),
    ('end', const ClayLight(AlignmentDirectional.centerEnd)),
    ('angle', ClayLight.angle(-math.pi / 3)),
  ])
    (id: 'light_$name', apply: (t) => t.copyWith(light: light)),
  for (final press in ClayPress.values)
    (id: 'press_${press.name}', apply: (t) => t.copyWith(press: press)),
  (
    id: 'edge',
    apply: (t) => t.copyWith(
      edge: BorderSide(color: t.colors.backgroundShade.withValues(alpha: 0.4)),
    ),
  ),
  // Outlines one radius can't draw: corners that differ, a bevel, a line
  // round a part of its own.
  (
    id: 'shape_corners',
    apply: (t) => t.copyWith(
      filledButtonStyle: const ClayStyle(
        corners: WidgetStatePropertyAll(_leaf),
      ),
      buttonStyle: const ClayStyle(corners: WidgetStatePropertyAll(_leaf)),
      groupStyle: const ClayStyle(
        corners: WidgetStatePropertyAll(
          RawCorners.vertical(
            top: RawCorner.extraLarge,
            bottom: RawCorner.small,
          ),
        ),
      ),
    ),
  ),
  (
    id: 'shape_bevel',
    apply: (t) => t.copyWith(
      filledButtonStyle: const ClayStyle(shape: _bevel),
      buttonStyle: const ClayStyle(shape: _bevel),
      groupStyle: const ClayStyle(shape: _bevel),
    ),
  ),
  (
    id: 'side',
    apply: (t) => t.copyWith(
      buttonStyle: ClayStyle(
        side: WidgetStatePropertyAll(
          BorderSide(color: t.colors.accentText, width: 2),
        ),
      ),
    ),
  ),
];

const _leaf = RawCorners.only(
  topStart: RawCorner.large,
  topEnd: RawCorner.extraSmall,
  bottomStart: RawCorner.extraSmall,
  bottomEnd: RawCorner.large,
);

const _bevel = WidgetStatePropertyAll<OutlinedBorder?>(
  BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
);

void main() {
  test('every option makes a theme of its own', () {
    final own = ClayThemeData.clay(Brightness.light);
    // The press the look ships with is shown for comparison.
    const shipped = {'default', 'press_sink'};
    for (final option in _options.where((o) => !shipped.contains(o.id))) {
      final theme = option.apply(own);
      expect(theme, isNot(own), reason: option.id);
      expect(ClayThemeData.lerp(own, theme, 1), theme, reason: option.id);
      expect(theme.copyWith(), theme, reason: option.id);
    }
  });
}
