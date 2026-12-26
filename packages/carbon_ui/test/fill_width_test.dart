// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    CarbonApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const CarbonProgressBar(value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const CarbonTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const CarbonDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const CarbonSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const CarbonMeter(value: 0.5, label: Text('Amount')),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => CarbonSlider(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => CarbonRangeSlider(
      values: const CarbonRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => CarbonRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a sparkline',
    host: _app,
    part: () => const CarbonSparkline(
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
