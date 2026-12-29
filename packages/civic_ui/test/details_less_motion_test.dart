// With less motion a CivicDetails has its height at once and its help fades in
// within 100 ms; shut, it is gone at once. With motion it unfolds as before.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const help = 'A council tax bill or a tenancy agreement.';

  Future<double> rest(WidgetTester tester) async {
    await tester.pumpWidget(
      const CivicApp(
        home: Center(
          child: CivicDetails(
            title: Text('Help with proof of address'),
            child: Text(help),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    return tester.getSize(find.byType(CivicDetails)).height;
  }

  double high(WidgetTester tester) =>
      tester.getSize(find.byType(CivicDetails)).height;

  // How much of the help shows.
  double shows(WidgetTester tester) => tester
      .widgetList<Opacity>(
        find.ancestor(of: find.text(help), matching: find.byType(Opacity)),
      )
      .fold(1, (all, one) => all * one.opacity);

  for (final (name, features) in const [
    ("an iPhone's setting", FakeAccessibilityFeatures(reduceMotion: true)),
    ('any other', FakeAccessibilityFeatures(disableAnimations: true)),
  ]) {
    testWidgets('with $name the help is there at once and fades in', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final shut = await rest(tester);
      await tester.tap(find.text('Help with proof of address'));
      await tester.pump();
      final open = high(tester);
      expect(open, greaterThan(shut + 20));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 10));
      expect(shows(tester), moreOrLessEquals(1, epsilon: 0.01));
      expect(high(tester), open);
      await tester.pump(const Duration(seconds: 1));
      expect(high(tester), open);

      await tester.tap(find.text('Help with proof of address'));
      await tester.pump();
      expect(find.text(help), findsNothing);
      expect(high(tester), shut);
    });
  }

  testWidgets('with motion it unfolds', (tester) async {
    final shut = await rest(tester);
    await tester.tap(find.text('Help with proof of address'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final half = high(tester);
    expect(shows(tester), 1);
    await tester.pump(const Duration(seconds: 1));
    expect(half, inExclusiveRange(shut, high(tester)));
  });
}
