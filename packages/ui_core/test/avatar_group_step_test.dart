import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The test's own font: a letter is as wide as its size.
const _style = TextStyle(fontSize: 10);

Future<double> _step(
  WidgetTester tester, {
  double step = 24,
  double size = 32,
  double ring = 2,
  List<(String, TextStyle)> initials = const [('AB', _style)],
  double Function(double width)? drawnWidth,
  double clearance = 1,
  bool boldText = false,
}) async {
  late double result;
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(boldText: boldText),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) {
            result = avatarGroupStep(
              context,
              step: step,
              size: size,
              ring: ring,
              initials: initials,
              drawnWidth: drawnWidth,
              clearance: clearance,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );
  return result;
}

void main() {
  testWidgets('keeps the design\'s overlap where the letters are free', (
    tester,
  ) async {
    // 20 wide in 32: 6 free at each side, 8 with the ring and the clearance.
    expect(await _step(tester, step: 29), 29);
    expect(await _step(tester, initials: const []), 24);
  });

  testWidgets('moves the faces apart until the ring is clear', (tester) async {
    // The next face begins its ring 2 before itself: 26 + 2 + 1.
    expect(await _step(tester), 29);
    expect(await _step(tester, ring: 0, clearance: 0), 26);
  });

  testWidgets('the widest initials decide for the row', (tester) async {
    expect(
      await _step(
        tester,
        initials: const [('A', _style), ('ABC', _style), ('AB', _style)],
      ),
      34,
    );
  });

  testWidgets('takes the width that a design draws the letters at', (
    tester,
  ) async {
    expect(await _step(tester, drawnWidth: (width) => width / 2), 24);
  });

  testWidgets('no letters, no width', (tester) async {
    expect(await _step(tester, initials: const [('', _style)]), 24);
  });
}
