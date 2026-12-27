// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    SpectrumApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const SpectrumTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const SpectrumSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => SpectrumSlider(value: 0.5, onChanged: (_) {}),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => SpectrumRangeSlider(
      values: const SpectrumRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const SpectrumDivider(),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
