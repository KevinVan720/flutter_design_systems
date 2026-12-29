// With less motion a CivicActionBar has its height at once, a CivicSplitView's
// panes fade in their place, all within 100 ms, and a CivicAccordion's arrow
// points the other way at once.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void calm(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  // How much of [what] shows.
  double shows(WidgetTester tester, Finder what) => tester
      .widgetList<Opacity>(
        find.ancestor(of: what, matching: find.byType(Opacity)),
      )
      .fold(1, (all, one) => all * one.opacity);

  testWidgets('an action bar is there at its height, and gone at once', (
    tester,
  ) async {
    calm(tester);
    Widget page(int count) => CivicApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: CivicActionBar(count: count, onClear: () {}, actions: const []),
      ),
    );
    double high() => tester.getSize(find.byType(CivicActionBar)).height;

    await tester.pumpWidget(page(0));
    await tester.pumpAndSettle();
    expect(high(), 0);
    await tester.pumpWidget(page(2));
    final open = high();
    expect(open, greaterThan(40));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 10));
    expect(
      shows(tester, find.byType(CivicLink)),
      moreOrLessEquals(1, epsilon: 0.01),
    );
    await tester.pumpAndSettle();
    expect(high(), open);
    await tester.pumpWidget(page(0));
    expect(high(), 0);
  });

  testWidgets('the panes of a split view fade in their place', (tester) async {
    calm(tester);
    Widget page({required bool second}) => CivicApp(
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 400,
          child: CivicSplitView(
            showSecond: second,
            first: const Text('List'),
            second: const Text('Record'),
          ),
        ),
      ),
    );
    final list = find.text('List', skipOffstage: false);
    final record = find.text('Record', skipOffstage: false);

    await tester.pumpWidget(page(second: false));
    await tester.pumpAndSettle();
    final at = tester.getTopLeft(list);
    await tester.pumpWidget(page(second: true));
    await tester.pump(const Duration(milliseconds: 40));
    expect(shows(tester, record), inExclusiveRange(0, 1));
    expect(tester.getTopLeft(list), at);
    final there = tester.getTopLeft(record);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 10));
    expect(shows(tester, record), moreOrLessEquals(1, epsilon: 0.01));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(record), there);
  });

  testWidgets("an accordion's arrow points the other way at once", (
    tester,
  ) async {
    calm(tester);
    await tester.pumpWidget(
      const CivicApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: CivicAccordion(
            sections: [
              CivicAccordionSection(title: 'Larder', child: Text('Shelves')),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Which way what stands beside "Show" and "Hide" is turned.
    List<double> ways() => [
      for (final mark in tester.widgetList<Transform>(
        find.descendant(
          of: find.byType(CivicAccordion),
          matching: find.byType(Transform),
        ),
      ))
        mark.transform.entry(0, 0),
    ];

    final shut = ways();
    await tester.tap(find.text('Larder'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final open = ways();
    expect(open, isNot(shut));
    await tester.pumpAndSettle();
    expect(ways(), open);
  });
}
