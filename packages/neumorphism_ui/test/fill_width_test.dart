// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    NeumorphicApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const NeumorphicMeter(label: Text('Amount'), value: 0.5),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const NeumorphicDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const NeumorphicLinearProgressIndicator(label: Text('Amount')),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => const NeumorphicSkeleton.lines(3),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const NeumorphicSkeleton.box(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder (row)',
    host: _app,
    part: () => const NeumorphicSkeleton.row(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => NeumorphicRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => NeumorphicRangeSlider(
      values: const RawRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const NeumorphicTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => const NeumorphicSlider(value: 0.5),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a progress bar (NeumorphicProgress)',
    host: _app,
    part: () => const NeumorphicProgress(value: 0.5),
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
