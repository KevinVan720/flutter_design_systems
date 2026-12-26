// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    ComicApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a range slider',
    host: _app,
    part: () => const ComicRangeSlider(
      label: 'Amount',
      values: RawRangeValues(0.3, 0.7),
    ),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const ComicMeter(label: Text('Amount'), value: 0.5),
  ),
  DesignFillWidthCheck(
    label: 'a divider',
    host: _app,
    part: () => const ComicDivider(),
  ),
  DesignFillWidthCheck(
    label: 'a slider',
    host: _app,
    part: () => const ComicSlider(label: 'Amount', value: 0.5),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const ComicLinearProgressIndicator(),
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const ComicSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const ComicTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => ComicRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
];

void main() {
  for (final check in _checks) {
    testWidgets('${check.label} fills the width it is given', (tester) async {
      expect(await check.check(tester), hasNoDesignProblems);
    });
  }
}
