// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawRangeValues;
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    CyberdeckApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const CyberdeckSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const CyberdeckTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => CyberdeckSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const CyberdeckProgressBar(value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => CyberdeckRangeSlider(
      values: const RawRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const CyberdeckMeter(value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const CyberdeckDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => CyberdeckRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
