// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    SketchApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const SketchProgressBar(value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const SketchTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => SketchRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const SketchDivider(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => SketchSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => SketchRangeSlider(
      values: const SketchRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const SketchSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const SketchMeter(value: 0.5, label: Text('Amount')),
  ),
  DesignFillWidthCheck(
    label: 'a sparkline',
    host: _app,
    part: () => const SketchSparkline(
      values: [1.0, 3.0, 2.0, 4.0],
      semanticLabel: 'Amount',
    ),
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
