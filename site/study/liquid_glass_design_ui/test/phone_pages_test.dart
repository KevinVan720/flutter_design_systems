import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

// On a phone a project and a task come in from the side over the page they were opened from and go back there, under a finger too, while the
// tab bar stays in its place and goes and comes over both.
void main() {
  setUpAll(
    () => rawLoadFonts({
      'Roboto': [
        for (final face in const ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/Roboto-$face.ttf',
      ],
    }),
  );

  Future<void> open(WidgetTester tester, String query) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?$query'));
    final settings = StintSettings(launch);
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      StintLiquidGlassDesign(
        launch: launch.sharing(settings),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await tester.pumpAndSettle();
  }

  final w = StintWords(StintLanguage.en), tabs = find.byType(GlassTabBar);
  Finder back() => find.bySemanticsLabel(w.back);
  // A line of the list.
  final row = find.widgetWithText(GlassListRow, 'Trail signs');
  double left(WidgetTester tester, Finder at) => tester.getTopLeft(at).dx;
  // Where the bar has the chosen tab's name.
  final tab = find.descendant(of: tabs, matching: find.text(w.projects)).first;
  // The bar of an opened page, as wide as the page.
  final page = find.byWidgetPredicate((w) => w is GlassNavigationBar && !w.large);

  testWidgets('a project comes over the list, which moves a little back, and the tab bar goes where it stands', (tester) async {
    await open(tester, 'page=projects');
    final stood = tester.getRect(tab), was = left(tester, row), at = tester.widget<GlassTabBar>(tabs).index;
    await tester.tap(row);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 50));
    expect(left(tester, page), inExclusiveRange(100, 380));
    expect(left(tester, row), inExclusiveRange(was - 121, was - 5));
    expect(tester.getRect(tab), rectMoreOrLessEquals(stood));
    await tester.pumpAndSettle();
    expect(tabs, findsNothing);
    expect(left(tester, page), 0);
    expect(row, findsNothing);

    // Back is the same the other way round, and the bar is there from the start.
    await tester.tap(back());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 80));
    expect(left(tester, page), inExclusiveRange(20, 402));
    expect(tester.getRect(tab), rectMoreOrLessEquals(stood));
    // It answers at once.
    await tester.tapAt(tester.getCenter(find.descendant(of: tabs, matching: find.text(w.tasks)).first));
    await tester.pumpAndSettle();
    expect(page, findsNothing);
    expect(tester.widget<GlassTabBar>(tabs).index, isNot(at));
    await tester.tapAt(stood.center);
    await tester.pumpAndSettle();
    expect(left(tester, row), was);
    expect(tester.getRect(tab), stood);
  });

  testWidgets('a finger from the edge takes it back, and may let it go half way', (tester) async {
    await open(tester, 'page=projects');
    await tester.tap(row);
    await tester.pumpAndSettle();
    for (final (way, goes) in const [(120.0, false), (260.0, true)]) {
      final finger = await tester.startGesture(const Offset(2, 430));
      for (var x = 0.0; x < way; x += 10) {
        await finger.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(left(tester, page), closeTo(way, 1), reason: 'under the finger');
      expect(tabs, findsOneWidget);
      // It rests before it lets go, so that nothing is thrown.
      await tester.pump(const Duration(milliseconds: 300));
      await finger.up();
      await tester.pumpAndSettle();
      expect(page, goes ? findsNothing : findsOneWidget);
      expect(tabs, goes ? findsOneWidget : findsNothing);
    }
    expect(row, findsOneWidget);
  });

  testWidgets('a mouse leaves the page where it is; the browser\'s Back takes it', (tester) async {
    await open(tester, 'page=projects');
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(2, 430), const Offset(300, 0), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 16));
    expect(left(tester, page), 0);
    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 96));
    expect(left(tester, page), inExclusiveRange(20, 402));
    await tester.pumpAndSettle();
    expect(row, findsOneWidget);
  });

  testWidgets('the list is where it was left', (tester) async {
    await open(tester, 'page=tasks');
    await tester.drag(find.byType(GlassListRow).at(3), const Offset(0, -260));
    await tester.pumpAndSettle();
    final task = find.byType(GlassListRow).hitTestable().at(2), at = tester.getRect(task);
    await tester.tap(task);
    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    await tester.tap(back());
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(GlassListRow).hitTestable().at(2)), at);
  });

  testWidgets('a task opened on Today goes back to Today, and one with changes asks before it goes', (tester) async {
    await open(tester, 'page=today');
    final task = find.byType(GlassListRow).hitTestable().last;
    await tester.tap(task);
    await tester.pumpAndSettle();
    expect(find.text(w.taskDetail), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'Another name');
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(2, 430), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text(w.taskDetail), findsOneWidget, reason: 'a finger does not drop what was typed');
    await tester.tap(back());
    await tester.pumpAndSettle();
    await tester.tap(find.text(w.discard));
    await tester.pumpAndSettle();
    expect(find.text(w.taskDetail), findsNothing);
    expect(tester.widget<GlassTabBar>(tabs).index, Place.today.index);
  });

  testWidgets('one page can be opened again while the last is on its way out', (tester) async {
    await open(tester, 'page=tasks');
    final task = find.byType(GlassListRow).hitTestable();
    await tester.tap(task.at(1));
    await tester.pumpAndSettle();
    await tester.tap(back());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.byType(GlassListRow).hitTestable().at(2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    expect(tabs, findsNothing);
    await tester.tap(back());
    await tester.pumpAndSettle();
    expect(tabs.hitTestable(), findsOneWidget);
  });

  testWidgets('right to left it comes from the left', (tester) async {
    await open(tester, 'page=projects&lang=ar');
    await tester.tap(find.byType(GlassListRow).hitTestable().at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 80));
    expect(left(tester, page), inExclusiveRange(-402, -20));
    await tester.pumpAndSettle();
    expect(left(tester, page), 0);
  });
}
