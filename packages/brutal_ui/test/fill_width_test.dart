// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    BrutalApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const BrutalProgressBar(),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const BrutalTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const BrutalRule(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => BrutalSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => BrutalRangeSlider(
      values: const BrutalRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const BrutalSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => BrutalSkeleton.lines(3),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const BrutalMeter(value: 0.5, label: Text('Amount')),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => BrutalRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
