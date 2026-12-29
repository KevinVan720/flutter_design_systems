// An iPhone's Reduce Motion reaches every part. Flutter hands it over apart from the
// setting of Android and the web, which MediaQuery.disableAnimations has.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  testWidgets('a page opens and closes in its place', (tester) async {
    reduceMotion(tester);
    const home = ValueKey('home'), page = ValueKey('page');
    await tester.pumpWidget(
      const ApplianceApp(home: SizedBox.expand(key: home)),
    );
    await tester.pump(const Duration(seconds: 1));
    final whole = tester.getRect(find.byKey(home));

    Future<void> stands(Key key) async {
      for (final wait in [0, 16, 60, 120]) {
        await tester.pump(Duration(milliseconds: wait));
        final part = find.byKey(key);
        if (part.evaluate().isNotEmpty) expect(tester.getRect(part), whole);
      }
    }

    final navigator = Navigator.of(tester.element(find.byKey(home)));
    navigator.push(
      AppliancePageRoute<void>(
        builder: (_) => const SizedBox.expand(key: page),
      ),
    );
    await stands(page);
    await tester.pumpAndSettle();
    navigator.pop();
    await stands(page);
    await tester.pumpAndSettle();
  });

  testWidgets('what waits stands still', (tester) async {
    reduceMotion(tester);
    await tester.pumpWidget(
      const ApplianceApp(
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [ApplianceProgressRing(), ApplianceSkeleton(height: 16)],
          ),
        ),
      ),
    );
    // It never settles while one of them moves.
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
