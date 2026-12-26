// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    RetroDesktopApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => RetroDesktopRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const RetroDesktopDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a divider (etched)',
    host: _app,
    part: () => const RetroDesktopDivider.etched(),
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const RetroDesktopMeter(label: Text('Amount'), value: 0.5),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => const RetroDesktopSkeleton(),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => RetroDesktopRangeSlider(
      values: const RawRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const RetroDesktopTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () =>
        const RetroDesktopLinearProgressIndicator(label: Text('Amount')),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => const RetroDesktopSlider(label: Text('Amount'), value: 0.5),
    ofItsOwn: true,
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
