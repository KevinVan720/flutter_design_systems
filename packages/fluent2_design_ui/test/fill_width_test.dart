// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    Fluent2App(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => Fluent2RangeSlider(
      values: const RawRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const Fluent2ProgressBar(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const Fluent2Skeleton(child: Fluent2SkeletonItem()),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder (Fluent2SkeletonItem)',
    host: _app,
    part: () => const Fluent2SkeletonItem(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const Fluent2TextField(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () =>
        Fluent2Slider(value: 0.5, onChanged: (_) {}, semanticLabel: 'Amount'),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => Fluent2RulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const Fluent2Divider(),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
