// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    PolariscopeApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const PolariscopeSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const PolariscopeMeter(value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const PolariscopeDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const PolariscopeProgressBar(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => PolariscopeSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => PolariscopeRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => PolariscopeRangeSlider(
      values: const PolariscopeRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const PolariscopeTextField(),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
