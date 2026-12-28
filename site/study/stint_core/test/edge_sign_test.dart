import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  const key = Key('key'), sign = Key('sign');

  Future<List<String>> open(
    WidgetTester tester,
    TextDirection direction, {
    bool atStart = false,
  }) async {
    final pressed = <String>[];
    final mark = StintEdgeSign(
      sign: 14,
      atStart: atStart,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => pressed.add('sign'),
        child: const SizedBox.square(
          key: key,
          dimension: 44,
          child: Center(child: SizedBox.square(key: sign, dimension: 14)),
        ),
      ),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: StintEdgeSigns(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => pressed.add('card'),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: atStart
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.end,
                    children: [mark],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return pressed;
  }

  for (final (direction, atStart, right) in [
    (TextDirection.ltr, false, true),
    (TextDirection.rtl, false, false),
    (TextDirection.ltr, true, false),
    (TextDirection.rtl, true, true),
  ]) {
    testWidgets('A sign ends on the edge of its line, '
        '${direction.name}${atStart ? ', at the start' : ''}', (tester) async {
      final pressed = await open(tester, direction, atStart: atStart);
      final drawn = tester.getRect(find.byKey(sign));
      expect(right ? drawn.right : drawn.left, right ? 280 : 20);

      // Pressed on the sign, past the edge, and in all of the room it has.
      final y = drawn.center.dy;
      for (final x in right ? [273.0, 290.0, 237.0] : [27.0, 10.0, 63.0]) {
        await tester.tapAt(Offset(x, y));
        expect(pressed, ['sign'], reason: '$x');
        pressed.clear();
      }
      // Beside both, the card is pressed.
      for (final x in right ? [297.0, 230.0] : [3.0, 70.0]) {
        await tester.tapAt(Offset(x, y));
        expect(pressed, ['card'], reason: '$x');
        pressed.clear();
      }
    });
  }

  testWidgets("A row's own key hears the press past the row's edge", (
    tester,
  ) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: StintEdgeSigns(
              child: StintWholeRow(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      StintEdgeSign(
                        sign: 14,
                        child: StintRowKey(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => pressed.add('key'),
                            child: const SizedBox.square(dimension: 44),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(290, 42));
    expect(pressed, ['key']);
  });

  testWidgets('What lies over the edge takes the press there', (tester) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            height: 84,
            child: StintEdgeSigns(
              child: Stack(
                children: [
                  Positioned.directional(
                    textDirection: TextDirection.ltr,
                    end: 20,
                    top: 20,
                    child: StintEdgeSign(
                      sign: 14,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => pressed.add('sign'),
                        child: const SizedBox.square(dimension: 44),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => pressed.add('cover'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(const Offset(290, 42));
    expect(pressed, ['cover']);
  });
}
