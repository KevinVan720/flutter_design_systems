// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    ClayApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const ClayProgressBar(value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const ClayTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => ClaySlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => ClayRangeSlider(
      values: const ClayRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const ClaySkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const ClayMeter(value: 0.5, label: Text('Amount')),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => ClayRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a sparkline',
    host: _app,
    part: () => const ClaySparkline(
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
