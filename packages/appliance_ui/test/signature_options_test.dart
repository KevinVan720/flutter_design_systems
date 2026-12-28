// Each signature option of Appliance's on a handful of parts, by day and by
// night.
library;

import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Option = ({
  String id,
  ApplianceThemeData Function(ApplianceThemeData theme) apply,
});

ApplianceThemeData _corners(
  ApplianceThemeData t, {
  RawCornerStyle? style,
  double scale = 1,
}) => t.copyWith(
  shapeScheme: t.shapeScheme.copyWith(
    corners: t.shapeScheme.corners
        .scaled(scale)
        .copyWith(style: style ?? t.shapeScheme.corners.style),
  ),
);

ApplianceThemeData _texture(
  ApplianceThemeData t,
  ApplianceTextureKind kind, [
  double strength = 1,
]) => t.copyWith(
  texture: ApplianceTexture(kind: kind, strength: strength),
);

ApplianceThemeData _lamp(
  ApplianceThemeData t,
  ApplianceLampForm form, {
  double size = 8,
  double glow = 1,
}) => t.copyWith(
  lamp: ApplianceLampStyle(form: form, size: size, glow: glow),
);

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  (
    id: 'texture_smooth',
    apply: (t) => t.copyWith(texture: ApplianceTexture.none),
  ),
  (
    id: 'texture_grain_strong',
    apply: (t) => _texture(t, ApplianceTextureKind.grain, 2),
  ),
  (
    id: 'texture_stipple',
    apply: (t) => _texture(t, ApplianceTextureKind.stipple),
  ),
  (id: 'texture_satin', apply: (t) => _texture(t, ApplianceTextureKind.satin)),
  (
    id: 'texture_ribbed',
    apply: (t) => _texture(t, ApplianceTextureKind.ribbed),
  ),
  (
    id: 'texture_perforated',
    apply: (t) => _texture(t, ApplianceTextureKind.perforated),
  ),
  (
    id: 'moulding_deep',
    apply: (t) =>
        t.copyWith(moulding: const ApplianceMoulding(travel: 3, light: 1.6)),
  ),
  (
    id: 'moulding_shallow',
    apply: (t) =>
        t.copyWith(moulding: const ApplianceMoulding(travel: 0.5, light: 0.5)),
  ),
  (
    id: 'seam_fine',
    apply: (t) => t.copyWith(moulding: const ApplianceMoulding(seamWidth: 1)),
  ),
  (
    id: 'seam_wide',
    apply: (t) => t.copyWith(moulding: const ApplianceMoulding(seamWidth: 3)),
  ),
  (id: 'lamp_pill', apply: (t) => _lamp(t, ApplianceLampForm.pill)),
  (id: 'lamp_ring', apply: (t) => _lamp(t, ApplianceLampForm.ring)),
  (id: 'lamp_square', apply: (t) => _lamp(t, ApplianceLampForm.square)),
  (id: 'lamp_bar', apply: (t) => _lamp(t, ApplianceLampForm.bar)),
  (
    id: 'lamp_glow',
    apply: (t) => _lamp(t, ApplianceLampForm.dot, size: 10, glow: 2),
  ),
  (
    id: 'knob_fluted',
    apply: (t) => t.copyWith(
      knob: const ApplianceKnobStyle(form: ApplianceKnobForm.fluted),
    ),
  ),
  (
    id: 'knob_smooth_dot',
    apply: (t) => t.copyWith(
      knob: const ApplianceKnobStyle(
        form: ApplianceKnobForm.smooth,
        mark: ApplianceKnobMark.dot,
      ),
    ),
  ),
  (
    id: 'display_vfd',
    // A VFD's glass is dark, its figures bright, by day as by night.
    apply: (t) => t.copyWith(
      display: ApplianceDisplayKind.vfd,
      colors: t.colors.copyWith(
        display: const Color(0xFF101614),
        onDisplay: const Color(0xFF8FF5DC),
      ),
    ),
  ),
  (
    id: 'display_eink',
    apply: (t) => t.copyWith(display: ApplianceDisplayKind.eInk),
  ),
  (id: 'corners_square', apply: (t) => _corners(t, scale: 0)),
  (id: 'corners_1_5', apply: (t) => _corners(t, scale: 1.5)),
  (id: 'corners_bevel', apply: (t) => _corners(t, style: RawCornerStyle.bevel)),
  (id: 'corners_notch', apply: (t) => _corners(t, style: RawCornerStyle.notch)),
  (
    id: 'keys_round',
    apply: (t) => t.copyWith(
      buttonStyle: ApplianceButton.styleFrom(shape: const StadiumBorder()),
      filledButtonStyle: ApplianceButton.styleFrom(
        shape: const StadiumBorder(),
      ),
    ),
  ),
  (
    id: 'keys_bevelled_shape',
    apply: (t) => t.copyWith(
      filledButtonStyle: ApplianceButton.styleFrom(
        shape: const BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    ),
  ),
  (
    id: 'keys_edge_flat',
    apply: (t) => t.copyWith(
      buttonStyle: ApplianceButton.styleFrom(
        depth: 0,
        side: BorderSide(color: t.colors.text, width: 2),
      ),
    ),
  ),
  (
    id: 'keys_shadow',
    apply: (t) => t.copyWith(
      filledButtonStyle: ApplianceButton.styleFrom(
        shadows: [
          BoxShadow(
            color: t.colors.signal.withValues(alpha: 0.45),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
    ),
  ),
  (id: 'motion_off', apply: (t) => t.copyWith(motion: ApplianceMotion.off)),
];

void main() {
  test('every option makes a theme of its own', () {
    final own = ApplianceThemeData.light();
    const shipped = {'default'};
    for (final option in _options.where((o) => !shipped.contains(o.id))) {
      final theme = option.apply(own);
      expect(theme, isNot(own), reason: option.id);
      expect(ApplianceThemeData.lerp(own, theme, 1), theme, reason: option.id);
      expect(theme.copyWith(), theme, reason: option.id);
    }
  });
}
