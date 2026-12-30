// What was written opens at its end and stays there, as a chat does: at once as a
// keyboard or a taller field takes room from it, and sliding to what is added.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';

void main() {
  for (final list in [false, true]) {
    group(list ? 'in a list' : 'in a box', () => _checks(list: list));
  }
}

void _checks({required bool list}) {
  Future<ScrollPosition> show(
    WidgetTester tester, {
    double window = 400,
    double field = 0,
    double said = 1000,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: window,
              child: StandsAtItsEnd(
                child: Builder(
                  builder: (context) {
                    final padding = EdgeInsets.only(bottom: field);
                    final written = OpensAtEnd(
                      count: 3,
                      own: false,
                      child: SizedBox(key: const Key('said'), height: said),
                    );
                    return list
                        ? ListView(padding: padding, children: [written])
                        : SingleChildScrollView(
                            padding: padding,
                            child: written,
                          );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Scrollable.of(tester.element(find.byKey(const Key('said'))))
        .position;
  }

  testWidgets('it stays at its end as the room for it changes', (tester) async {
    await show(tester);
    await tester.pump();
    for (final (window, field) in [
      (300.0, 0.0),
      (300.0, 60.0),
      (180.0, 60.0),
      (400.0, 0.0),
    ]) {
      final page = await show(tester, window: window, field: field);
      expect(page.pixels, 1000 + field - window);
    }
  });

  testWidgets('it slides to what is added, after a keyboard as well', (
    tester,
  ) async {
    await show(tester);
    await tester.pump();
    await show(tester, window: 200);
    var page = await show(tester);
    expect(page.pixels, 600);
    page = await show(tester, said: 1100);
    expect(page.pixels, 600);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(page.pixels, inExclusiveRange(600, 700));
    await tester.pumpAndSettle();
    expect(page.pixels, 700);
  });

  testWidgets('a reader further up stays there', (tester) async {
    final page = await show(tester);
    await tester.pump();
    page.jumpTo(250);
    await show(tester, window: 200);
    expect(page.pixels, 250);
    await show(tester, window: 200, said: 1100);
    await tester.pumpAndSettle();
    expect(page.pixels, 250);
  });
}
