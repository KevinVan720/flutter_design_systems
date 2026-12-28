// Each signature option of Brutal's on a handful of parts, by day and by night.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Option = ({
  String id,
  BrutalThemeData Function(BrutalThemeData theme) apply,
});

final _options = <_Option>[
  (id: 'default', apply: (t) => t),
  (
    id: 'shadow_offset',
    apply: (t) =>
        t.copyWith(shadow: const BrutalShadow(offset: Offset(10, 10))),
  ),
  (
    id: 'shadow_colour',
    apply: (t) => t.copyWith(shadow: BrutalShadow(color: t.colors.pink)),
  ),
  for (final fill in BrutalShadowFill.values.skip(1))
    (
      id: 'shadow_${fill.name}',
      apply: (t) => t.copyWith(
        shadow: BrutalShadow(offset: const Offset(6, 6), fill: fill),
      ),
    ),
  (
    id: 'shadow_hatched_weight_3',
    apply: (t) => t.copyWith(
      shadow: const BrutalShadow(
        offset: Offset(6, 6),
        fill: BrutalShadowFill.hatched,
        weight: 3,
      ),
    ),
  ),
  (id: 'shadow_none', apply: (t) => t.copyWith(shadow: BrutalShadow.none)),
  (
    id: 'button_own_shadow',
    apply: (t) => t.copyWith(
      filledButtonStyle: BrutalButton.styleFrom(
        shadow: BrutalShadow(
          offset: const Offset(8, 8),
          color: t.colors.violet,
          fill: BrutalShadowFill.hatched,
        ),
      ),
    ),
  ),
  (
    id: 'block_depth_half',
    apply: (t) => t.copyWith(
      blockStyle: const BrutalStyle(depth: WidgetStatePropertyAll(.5)),
    ),
  ),
  (
    id: 'block_soft_shadow',
    apply: (t) => t.copyWith(
      blockStyle: const BrutalStyle(
        shadows: WidgetStatePropertyAll([
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ]),
      ),
    ),
  ),
  (id: 'rule_6', apply: (t) => t.copyWith(borderWidth: 6)),
  (
    id: 'rule_double',
    apply: (t) =>
        t.copyWith(borderWidth: 3, borderLine: BrutalBorderLine.double),
  ),
  (id: 'rule_colour', apply: (t) => t.copyWith(borderColor: t.colors.blue)),
  (
    id: 'shape_rounded',
    apply: (t) => t.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  (id: 'shape_stadium', apply: (t) => t.copyWith(shape: const StadiumBorder())),
  (
    id: 'shape_beveled',
    apply: (t) => t.copyWith(
      shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  ),
  for (final press in BrutalPress.values)
    (id: 'press_${press.name}', apply: (t) => t.copyWith(press: press)),
  (
    id: 'lettering_as_written',
    apply: (t) => t.copyWith(lettering: BrutalLettering.asWritten),
  ),
  for (final form in BrutalFocusForm.values) ...[
    (
      id: 'focus_${form.name}_button',
      apply: (t) => t.copyWith(focusStyle: BrutalFocusStyle(form: form)),
    ),
    (
      id: 'focus_${form.name}_field',
      apply: (t) => t.copyWith(focusStyle: BrutalFocusStyle(form: form)),
    ),
  ],
];

void main() {
  test('every option makes a theme of its own', () {
    final own = BrutalThemeData.light();
    // The press and focus the look ships with are shown for comparison.
    const shipped = {
      'default',
      'press_sink',
      'focus_bar_button',
      'focus_bar_field',
    };
    for (final option in _options.where((o) => !shipped.contains(o.id))) {
      final theme = option.apply(own);
      expect(theme, isNot(own), reason: option.id);
      expect(BrutalThemeData.lerp(own, theme, 1), theme, reason: option.id);
    }
  });
}
