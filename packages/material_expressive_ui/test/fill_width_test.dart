// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    ExpressiveApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => ExpressiveRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const ExpressiveSkeleton(height: 16),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => const ExpressiveSkeleton.text(),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const ExpressiveDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => ExpressiveSlider(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () =>
        ExpressiveRangeSlider(start: 0.3, end: 0.7, onChanged: (_, _) {}),
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () =>
        const ExpressiveMeter(label: Text('Amount'), value: 0.5, limit: 0.5),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
