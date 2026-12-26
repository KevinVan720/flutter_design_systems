// The parts that fill the width they are given: in a column from its start, in
// a stretched one, in a list and beside something else.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    StudioApp(debugShowCheckedModeBanner: false, home: home);

final _checks = <DesignFillWidthCheck>[
  DesignFillWidthCheck(
    label: 'a text field',
    host: _app,
    part: () => const StudioTextField(),
  ),
  DesignFillWidthCheck(
    label: 'a progress bar',
    host: _app,
    part: () => const StudioProgressBar(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a placeholder',
    host: _app,
    part: () => const StudioSkeleton(),
    ofItsOwn: true,
  ),
  DesignFillWidthCheck(
    label: 'a ruler',
    host: _app,
    part: () => StudioRulerPicker(value: 0.5, onChanged: (_) {}),
  ),
  DesignFillWidthCheck(
    label: 'a meter',
    host: _app,
    part: () => const StudioMeter(level: 0.5),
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
