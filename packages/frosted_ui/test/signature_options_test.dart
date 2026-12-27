// Each signature option of Frosted's on a handful of parts over the backdrop,
// by day and by night. Motion moves nothing a still frame shows; the presets
// carry it.

import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

/// A picture painted here for the image backdrop: a dusk over hills.
late final MemoryImage _picture;

/// A light picture painted here: a pale morning, light enough by night that
/// the page's words take the day's ink over it.
late final MemoryImage _lightPicture;

typedef _Option = ({
  String id,
  FrostedThemeData Function(FrostedThemeData theme) apply,
});

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  (
    id: 'accent_teal',
    apply: (t) => FrostedThemeData.from(
      accent: const Color(0xFF0B7D8C),
      brightness: t.brightness,
    ),
  ),
  (
    id: 'thickness_ultra_thin',
    apply: (t) => t.copyWith(thickness: FrostedGlassThickness.ultraThin),
  ),
  (
    id: 'thickness_ultra_thick',
    apply: (t) => t.copyWith(thickness: FrostedGlassThickness.ultraThick),
  ),
  (id: 'opaque_materials', apply: (t) => t.copyWith(opaqueMaterials: true)),
  (id: 'grain_fine', apply: (t) => t.copyWith(grain: FrostedGrain.fine)),
  (id: 'grain_coarse', apply: (t) => t.copyWith(grain: FrostedGrain.coarse)),
  (id: 'rim_none', apply: (t) => t.copyWith(rim: FrostedRim.none)),
  (
    id: 'rim_bright_wide',
    apply: (t) => t.copyWith(rim: const FrostedRim(width: 1.5, strength: 1.6)),
  ),
  (
    id: 'rim_from_upper_left',
    apply: (t) => t.copyWith(rim: const FrostedRim(angle: -40)),
  ),
  (
    id: 'lights_0.4',
    apply: (t) => t.copyWith(lights: t.lights.copyWith(strength: 0.4)),
  ),
  (
    id: 'backdrop_plain',
    apply: (t) => t.copyWith(backdrop: const FrostedBackdrop.plain()),
  ),
  (
    id: 'backdrop_night',
    apply: (t) => t.copyWith(backdrop: const FrostedBackdrop.night()),
  ),
  // The thinnest glass over the night sky: its blur still softens every star
  // behind a word.
  (
    id: 'backdrop_night_ultra_thin',
    apply: (t) => t.copyWith(
      backdrop: const FrostedBackdrop.night(),
      thickness: FrostedGlassThickness.ultraThin,
    ),
  ),
  (
    id: 'backdrop_decoration',
    apply: (t) => t.copyWith(
      backdrop: FrostedBackdrop.decoration(
        BoxDecoration(
          gradient: SweepGradient(
            center: const Alignment(-0.4, -0.6),
            colors: [
              t.lights.lilac,
              t.lights.rose,
              t.lights.peach,
              t.lights.lilac,
            ],
          ),
        ),
      ),
    ),
  ),
  (
    id: 'backdrop_image',
    apply: (t) => t.copyWith(backdrop: FrostedBackdrop.image(_picture)),
  ),
  // By night the words straight on the page take the day's ink over it.
  (
    id: 'backdrop_image_light',
    apply: (t) => t.copyWith(backdrop: FrostedBackdrop.image(_lightPicture)),
  ),
  (id: 'corners_x0.5', apply: (t) => t.copyWith(shapeScheme: _corners(0.5))),
  (id: 'corners_x1.5', apply: (t) => t.copyWith(shapeScheme: _corners(1.5))),
  (
    id: 'corners_continuous_x1.25',
    apply: (t) => t.copyWith(
      shapeScheme: _corners(1.25, style: RawCornerStyle.continuous),
    ),
  ),
  (
    id: 'density_compact',
    apply: (t) => t.copyWith(density: FrostedDensity.compact),
  ),
  (
    id: 'density_roomy',
    apply: (t) =>
        t.copyWith(density: const FrostedDensity(horizontal: 1, vertical: 1)),
  ),
  (
    id: 'one_face',
    apply: (t) => t.copyWith(displayTypeface: FrostedThemeData.defaultTypeface),
  ),
];

void main() {
  test('every option changes the theme', () {
    for (final b in Brightness.values) {
      final own = FrostedThemeData.opal(b);
      for (final o in _options.skip(1)) {
        expect(o.apply(own), isNot(own), reason: o.id);
      }
    }
  });
}
