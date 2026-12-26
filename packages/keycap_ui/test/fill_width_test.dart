// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    KeycapApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const KeycapProgressBar(),
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const KeycapMeter(label: Text('Amount'), value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const KeycapSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => KeycapSkeleton.lines(3),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const KeycapTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => KeycapRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const KeycapDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => KeycapSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => KeycapRangeSlider(
      values: const RawRangeValues(0.3, 0.7),
      onChanged: (_) {},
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
