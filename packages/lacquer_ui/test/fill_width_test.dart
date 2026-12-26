// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    LacquerApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const LacquerTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => LacquerRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => LacquerSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => LacquerRangeSlider(
      values: const LacquerRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const LacquerProgressBar(),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const LacquerSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const LacquerMeter(value: 0.5, label: Text('Amount')),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const LacquerDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a sparkline',
    host: _app,
    part: () => const LacquerSparkline(
      values: [1.0, 3.0, 2.0, 4.0],
      semanticLabel: 'Amount',
    ),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
