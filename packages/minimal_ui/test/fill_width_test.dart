// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    MinimalApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const MinimalSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => const MinimalSkeleton.text(),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const MinimalMeter(label: Text('Amount'), value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => MinimalRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const MinimalLinearProgressIndicator(semanticLabel: 'Amount'),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => const MinimalRangeSlider(
      label: Text('Amount'),
      values: RawRangeValues(0.3, 0.7),
    ),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => const MinimalSlider(value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const MinimalTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const MinimalDivider(),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
