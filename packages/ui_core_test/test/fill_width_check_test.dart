import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _grey = ColoredBox(color: Color(0xFF333333));

DesignFillWidthCheck _check(
  Widget part, {
  bool ofItsOwn = false,
  int lines = 1,
}) => DesignFillWidthCheck(
  host: (child) => MaterialApp(home: Material(child: child)),
  part: () => part,
  ofItsOwn: ofItsOwn,
  lines: lines,
);

Widget _lines(double last) => LimitedBox(
  maxWidth: 160,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      for (final share in [1.0, 1.0, last])
        FractionallySizedBox(
          widthFactor: share,
          child: const SizedBox(
            height: 12,
            width: double.infinity,
            child: _grey,
          ),
        ),
    ],
  ),
);

void main() {
  testWidgets('a height alone is nothing in a Column from its start', (
    tester,
  ) async {
    final report = await _check(
      const SizedBox(height: 16, child: _grey),
      ofItsOwn: true,
    ).check(tester);
    expect(report.problems, [
      'in a Column from its start: 0 wide where there is room for 360',
      'in a Row: draws nothing',
    ]);
  });

  testWidgets('one as wide as it is let fills, and throws in a Row', (
    tester,
  ) async {
    const part = SizedBox(width: double.infinity, height: 16, child: _grey);
    expect(await _check(part).check(tester), hasNoDesignProblems);
    expect(
      (await _check(part, ofItsOwn: true).check(tester)).problems.single,
      startsWith('in a Row: throws "'),
    );
  });

  testWidgets('one with a width of its own passes in a Row', (tester) async {
    expect(
      await _check(
        const LimitedBox(
          maxWidth: 160,
          child: SizedBox(width: double.infinity, height: 16, child: _grey),
        ),
        ofItsOwn: true,
      ).check(tester),
      hasNoDesignProblems,
    );
  });

  testWidgets('one that takes the room and draws nothing in it is named', (
    tester,
  ) async {
    final report = await _check(
      const SizedBox(width: double.infinity, height: 16),
    ).check(tester);
    expect(report.problems, hasLength(4));
    expect(report.problems.first, 'in a Column from its start: draws nothing');
  });

  testWidgets("a paragraph's last line is 60 % as wide", (tester) async {
    expect(
      await _check(_lines(0.6), ofItsOwn: true, lines: 3).check(tester),
      hasNoDesignProblems,
    );
    expect((await _check(_lines(0.7), lines: 3).check(tester)).problems, [
      'its last line is 70 % as wide as its first, not 60 %',
    ]);
  });

  testWidgets("Flutter's own fill", (tester) async {
    for (final part in [
      const Divider(),
      const LinearProgressIndicator(value: 0.5),
      const TextField(),
      Slider(value: 0.5, onChanged: (_) {}),
    ]) {
      expect(await _check(part).check(tester), hasNoDesignProblems);
    }
  });
}
