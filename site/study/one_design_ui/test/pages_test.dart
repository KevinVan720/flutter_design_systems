// A phone's pages: what opens over another moves the same way, forward and back.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_one_design/stint_one_design.dart';

Finder _named(String name) => find.byWidgetPredicate(
  (v) =>
      v is OneIconButton && v.semanticLabel == name ||
      v is OneFloatingActionButton && v.semanticLabel == name,
);

void main() {
  const w = StintWords();

  Future<void> rest(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> launch(
    WidgetTester tester,
    String address, [
    double width = 384,
  ]) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = Size(width, 832);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintOneDesign(
        key: UniqueKey(),
        launch: StintLaunch.fromUri(Uri.parse('/?$address')),
        repository: StintRepository(clock: () => studyMorning),
      ),
    );
    await rest(tester);
  }

  final pages = find.byType(OnePage);
  double left(WidgetTester tester) => tester.getTopLeft(pages.last).dx;
  Finder place(Place place) => find.text(w.placeShort(place)).hitTestable();

  // Where the uppermost page stands in the next frames.
  Future<List<double>> way(WidgetTester tester, [int frames = 26]) async {
    final all = <double>[];
    await tester.pump();
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      all.add(left(tester));
    }
    return all;
  }

  void comesIn(List<double> way, String reason) {
    expect(way.first, inExclusiveRange(150, 384), reason: reason);
    for (var i = 1; i < way.length; i++) {
      expect(way[i], lessThanOrEqualTo(way[i - 1] + 0.01), reason: reason);
    }
    expect(way.last, closeTo(0, 0.01), reason: reason);
  }

  final search = find.byWidgetPredicate(
    (v) => v is OneIconButton && v.semanticLabel == w.search,
  );
  final back = find.byWidgetPredicate(
    (v) => v is OneIconButton && v.semanticLabel == 'Back',
  );

  for (final (name, address, open) in [
    ('Settings', 'page=today', _named(w.settings)),
    ('a task on Today', 'page=today', find.byType(OneListTile)),
    ('a new task on Today', 'page=today', _named(w.newTask)),
    ('a new task on Time', 'page=time', _named(w.newTask)),
    ('a task', 'page=tasks', find.byType(OneListTile)),
    ('a project', 'page=projects', find.byType(OneListTile)),
    ('a setting', 'page=settings', find.text(w.weekTarget)),
  ]) {
    testWidgets('$name comes in from the side and goes back there', (
      tester,
    ) async {
      await launch(tester, address);
      final from = tester.widget<OnePage>(pages).key;
      final under = tester.element(pages);
      await tester.ensureVisible(open.first);
      await tester.pump();
      await tester.tap(open.hitTestable().first);
      comesIn(await way(tester), name);
      await rest(tester);
      // By its button.
      await tester.tap(back.hitTestable().last);
      final out = await way(tester, 12);
      expect(out.first, greaterThan(0));
      expect(out.last, greaterThan(250));
      await rest(tester);
      expect(pages, findsOneWidget);
      expect(tester.widget<OnePage>(pages).key, from);
      expect(tester.element(pages), under, reason: 'the page is the same one');
      // With a finger from the edge.
      await tester.ensureVisible(open.first);
      await tester.pump();
      await tester.tap(open.hitTestable().first);
      await rest(tester);
      final finger = await tester.startGesture(const Offset(4, 400));
      await finger.moveBy(const Offset(30, 0));
      await finger.moveBy(const Offset(120, 0));
      await tester.pump();
      expect(pages, findsNWidgets(2), reason: 'both are there to be seen');
      await finger.up();
      await rest(tester);
      expect(tester.widget<OnePage>(pages).key, from);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the bar of places goes aside with its page', (tester) async {
    await launch(tester, 'page=today');
    final time = find.text(w.placeShort(Place.time));
    final at = tester.getCenter(time);
    await tester.tap(find.bySemanticsLabel(w.settings).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getCenter(time).dx, lessThan(at.dx - 20));
    expect(tester.getCenter(time).dy, at.dy);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the search comes in where it stands, and a task found opens '
      'over it', (tester) async {
    await launch(tester, 'page=tasks');
    await tester.tap(search.hitTestable().first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(pages, findsNWidgets(2));
    expect(left(tester), 0);
    final shown = tester
        .widgetList<FadeTransition>(
          find.ancestor(of: pages.last, matching: find.byType(FadeTransition)),
        )
        .map((v) => v.opacity.value);
    expect(shown, contains(closeTo(0.5, 0.02)));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.enterText(find.byType(EditableText), 'proof');
    await rest(tester);
    await tester.tap(find.byType(OneListTile).hitTestable().first);
    comesIn(await way(tester), 'a task found');
    await tester.tap(back.hitTestable().last);
    await rest(tester);
    // The search is there as it was left.
    expect(find.text('proof'), findsOneWidget);
    expect(place(Place.time), findsNothing);
    await tester.tap(back.hitTestable().last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(left(tester), 0);
    await rest(tester);
    expect(find.byType(OneSearchField), findsNothing);
    expect(place(Place.time), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
