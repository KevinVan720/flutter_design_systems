// Each signature option of Material Expressive on a handful of parts (two
// buttons, a card with chips, an outlined field, a floating action button, an
// avatar, a switch, status tags and a headline), by day and by night. Motion
// schemes and the expression budget are not drawn in a still: motion_test and
// hero_test cover them.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'gallery_support.dart' show loadExpressiveFonts;

typedef _Option = ({
  String id,
  ExpressiveThemeData Function(ExpressiveThemeData theme) apply,
});

const _violet = Color(0xFF6750A4);
const _teal = Color(0xFF00897B);

ExpressiveThemeData _corners(
  ExpressiveThemeData t, {
  RawCornerStyle style = RawCornerStyle.round,
  double scale = 1,
  double? fullMaxRadius,
}) {
  final c = t.shapeScheme.corners;
  return t.copyWith(
    shapeScheme: t.shapeScheme.copyWith(
      corners: RawCornerScale(
        style: style,
        extraSmall: c.extraSmall * scale,
        small: c.small * scale,
        medium: c.medium * scale,
        large: c.large * scale,
        extraLarge: c.extraLarge * scale,
        fullMaxRadius: fullMaxRadius,
      ),
    ),
  );
}

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  for (final variant in ExpressiveSchemeVariant.values.skip(1))
    (
      id: 'variant_${variant.name}',
      apply: (t) => ExpressiveThemeData.from(
        seed: _violet,
        brightness: t.brightness,
        variant: variant,
      ),
    ),
  for (final (name, level) in const [
    ('minus_1', -1.0),
    ('half', .5),
    ('1', 1.0),
  ])
    (
      id: 'contrast_$name',
      apply: (t) => ExpressiveThemeData.from(
        seed: _violet,
        brightness: t.brightness,
        contrastLevel: level,
      ),
    ),
  (
    id: 'status_teal',
    apply: (t) =>
        ExpressiveThemeData.from(seed: _teal, brightness: t.brightness),
  ),
  (
    id: 'status_teal_harmonized',
    apply: (t) => ExpressiveThemeData.from(
      seed: _teal,
      brightness: t.brightness,
      harmonizeStatus: true,
    ),
  ),
  (id: 'corners_half', apply: (t) => _corners(t, scale: .5)),
  (id: 'corners_double', apply: (t) => _corners(t, scale: 2)),
  for (final style in RawCornerStyle.values.skip(1))
    (id: 'corner_${style.name}', apply: (t) => _corners(t, style: style)),
  (id: 'full_max_radius_8', apply: (t) => _corners(t, fullMaxRadius: 8)),
  for (final stroke in const [2.0, 3.0])
    (
      id: 'stroke_${stroke.toInt()}',
      apply: (t) =>
          t.copyWith(shapeScheme: t.shapeScheme.copyWith(stroke: stroke)),
    ),
  for (final (name, depth) in const [('0', 0.0), ('2', 2.0)])
    (
      id: 'depth_$name',
      apply: (t) =>
          t.copyWith(shapeScheme: t.shapeScheme.copyWith(depth: depth)),
    ),
  (
    id: 'library_shapes',
    apply: (t) => t.copyWith(
      floatingActionButtonTheme: const ExpressiveComponentThemeData(
        shape: WidgetStatePropertyAll(
          ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie9Sided),
        ),
      ),
      avatarTheme: const ExpressiveComponentThemeData(
        shape: WidgetStatePropertyAll(
          ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.sunny),
        ),
      ),
    ),
  ),
  (id: 'pressed', apply: (t) => t),
  (
    id: 'pressed_state_layers_strong',
    apply: (t) => t.copyWith(
      stateLayers: const ExpressiveStateLayers(
        hoverOpacity: .12,
        focusOpacity: .16,
        pressedOpacity: .3,
        draggedOpacity: .3,
      ),
    ),
  ),
  (
    id: 'density_compact',
    apply: (t) => t.copyWith(density: ExpressiveDensity.compact),
  ),
  (
    id: 'density_plus_2',
    apply: (t) => t.copyWith(
      density: const ExpressiveDensity(horizontal: 2, vertical: 2),
    ),
  ),
  (
    id: 'lettering_jost',
    apply: (t) => t.copyWith(
      type: t.type.copyWith(
        display: ExpressiveTextTheme.jost,
        text: ExpressiveTextTheme.jost,
      ),
    ),
  ),
  (
    id: 'lettering_overrides',
    apply: (t) => t.copyWith(
      type: t.type.copyWith(
        overrides: const {
          ExpressiveTextRole.headline: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: -.5,
          ),
          ExpressiveTextRole.label: TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        },
      ),
    ),
  ),
  (
    id: 'part_themes_chosen_ink',
    apply: (t) {
      final chosen = ExpressiveComponentThemeData(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? t.colors.primary : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? t.colors.onPrimary : null,
        ),
      );
      return t.copyWith(chipTheme: chosen, switchTheme: chosen);
    },
  ),
];

void main() {
  setUpAll(loadExpressiveFonts);

  test('every option is a theme value, kept through copyWith', () {
    for (final option in _options) {
      final theme = option.apply(ExpressiveThemeData.baseline());
      expect(theme.copyWith(), theme, reason: option.id);
    }
  });

  testWidgets('a stroke scales the parts\' own outlines, not an app\'s side', (
    tester,
  ) async {
    final base = ExpressiveThemeData.baseline();
    expect(base.lineWidth(1), 1);
    final heavy = base.copyWith(
      shapeScheme: base.shapeScheme.copyWith(stroke: 3),
    );
    expect(heavy.lineWidth(1), 3);
    expect(heavy.lineWidth(2), 6);
    expect(heavy.lineWidth(0), 0);
  });

  test('depth scales the shadows, 0 casts none', () {
    final base = ExpressiveThemeData.baseline();
    expect(base.elevation.depth, 1);
    final flat = base.copyWith(
      shapeScheme: base.shapeScheme.copyWith(depth: 0),
    );
    expect(flat.elevation.depth, 0);
  });

  test('a corner style draws every step below full; full stays round and '
      'stops at its cap', () {
    final base = ExpressiveThemeData.baseline();
    final cut = _corners(base, style: RawCornerStyle.bevel, fullMaxRadius: 8);
    expect(cut.shapes.medium.style, RawCornerStyle.bevel);
    // A pill or a circle keeps its round form in every style.
    expect(cut.shapes.full.style, RawCornerStyle.round);
    const rect = Rect.fromLTWH(0, 0, 120, 40);
    expect(cut.shapes.full.radiiOn(rect).topLeft, const Radius.circular(8));
    expect(base.shapes.full.radiiOn(rect).topLeft, const Radius.circular(20));
  });

  test('role overrides lay over the scale, the weight axis following', () {
    final base = ExpressiveThemeData.baseline().type;
    final heavy = base.copyWith(
      overrides: const {
        ExpressiveTextRole.headline: TextStyle(fontWeight: FontWeight.w800),
      },
    );
    expect(heavy.headlineSmall.fontWeight, FontWeight.w800);
    expect(
      heavy.headlineSmall.fontVariations,
      contains(const FontVariation.weight(800)),
    );
    expect(heavy.bodyLarge, base.bodyLarge);
    expect(heavy, isNot(base));
    expect(base.copyWith(overrides: const {}), base);
  });
}
