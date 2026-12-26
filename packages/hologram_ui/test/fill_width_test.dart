// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    HologramApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const HologramSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder (text)',
    host: _app,
    part: () => const HologramSkeleton.text(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const HologramTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => HologramRangeSlider(
      values: const HologramRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const HologramMeter(value: 0.5),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const HologramProgress(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => HologramSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const HologramDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => HologramRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
