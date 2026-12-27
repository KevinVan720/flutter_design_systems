// A task's comments over a phone's keyboard: the page's heading goes out at the top, and the last comment is there to be
// read.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_civic/stint_civic.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  const w = StintWords();
  final phone = TargetPlatformVariant.mobile();

  Future<void> open(WidgetTester tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874)
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintCivic(
        launch: StintLaunch.fromUri(
          Uri.parse('https://stint.example/?page=comments'),
        ),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field() => find.byType(CivicTextField).last;
  Rect last(WidgetTester tester) =>
      tester.getRect(find.byType(CivicMessageBubble).last);

  Future<void> keyboard(WidgetTester tester, {required bool up}) async {
    for (final height in up ? [80.0, 240.0, 328.0] : [240.0, 80.0, 0.0]) {
      tester.view
        ..viewInsets = FakeViewPadding(bottom: height)
        ..padding = FakeViewPadding(top: 62, bottom: height == 0 ? 34 : 0);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('the last comment stands over the field', (tester) async {
    await open(tester);
    expect(find.text(w.taskDetail).hitTestable(), findsOneWidget);
    await tester.showKeyboard(field());
    await keyboard(tester, up: true);
    expect(find.text(w.taskDetail).hitTestable(), findsNothing);
    final edge = tester.getRect(field()).top;
    expect(last(tester).bottom, lessThan(edge));
    expect(last(tester).bottom, greaterThan(edge - 80));

    // It is still there as the keyboard goes.
    await keyboard(tester, up: false);
    expect(last(tester).bottom, lessThan(tester.getRect(field()).top));
  }, variant: phone);

  testWidgets('a reader who went up is left there while the field grows', (
    tester,
  ) async {
    await open(tester);
    await tester.showKeyboard(field());
    await keyboard(tester, up: true);
    await tester.dragFrom(const Offset(201, 200), const Offset(0, 120));
    await tester.pumpAndSettle();
    final at = last(tester);
    await tester.enterText(field(), 'One line\nand a second');
    await tester.pumpAndSettle();
    expect(last(tester), at);
  }, variant: phone);

  testWidgets('without a keyboard the page stays where it is', (tester) async {
    await open(tester);
    final at = last(tester);
    await tester.showKeyboard(field());
    await tester.pumpAndSettle();
    expect(last(tester), at);
  }, variant: phone);
}
