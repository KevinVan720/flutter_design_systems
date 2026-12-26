// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    LedgerApp(currency: 'EUR', debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const LedgerProgressBar(label: Text('Amount')),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder for three lines',
    host: _app,
    part: () => const LedgerSkeleton(),
    ofItsOwn: true,
    lines: 3,
  ),
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => LedgerRangeSlider(
      label: const Text('Amount'),
      values: const LedgerRangeValues(0.3, 0.7),
      onChanged: (_) {},
    ),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => const LedgerSlider(label: Text('Amount'), value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const LedgerDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const LedgerTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => LedgerRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
