// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawRangeValues;
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    TermApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const TermTextField(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => const TermSkeleton(),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => TermRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const TermDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () =>
        TermSlider(value: 0.5, onChanged: (_) {}, semanticLabel: 'Amount'),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => TermRangeSlider(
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
