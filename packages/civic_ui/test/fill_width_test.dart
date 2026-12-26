// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    CivicApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const CivicProgressBar(label: Text('Amount')),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => CivicRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => const CivicSkeleton(child: CivicSkeletonText()),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => CivicSlider(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => CivicRangeSlider(
      values: const RawRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const CivicTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const CivicMeter(label: Text('Amount'), value: 0.5, max: 1),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
