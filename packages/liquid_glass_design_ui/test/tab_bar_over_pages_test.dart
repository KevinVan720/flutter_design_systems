import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/bar_flight.dart' show BarFlight;

import 'scene.dart';

// The tab bar of a page stays in its place as another page comes over that one: it fades, and it is there again at once on the way back.
void main() {
  SceneBinding.instance;
  const beat = Duration(microseconds: 16667), wide = 402.0;
  late GlobalKey<NavigatorState> navigator;
  late List<int> chosen;

  setUp(() {
    navigator = GlobalKey();
    chosen = [];
  });

  Widget bar([int index = 0, GlassSearchTab? search]) => Positioned(
    left: 21,
    right: 21,
    bottom: 21,
    child: GlassTabBar(
      index: index,
      onChanged: chosen.add,
      search: search,
      tabs: [
        for (final name in ['Today', 'Places', 'Friends', 'More'])
          GlassTab(label: name, icon: const SizedBox.square(dimension: 20)),
      ],
    ),
  );
  Widget page(String name, {bool tabs = false}) => ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: Stack(
      children: [
        Positioned.fill(child: Center(child: Text(name))),
        if (tabs) bar(),
      ],
    ),
  );

  Future<void> open(
    WidgetTester t, {
    Widget? home,
    TextDirection words = TextDirection.ltr,
    bool reduceMotion = false,
  }) async {
    await ready(t, size: const Size(wide, 874));
    t.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(reduceMotion: reduceMotion);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(
      GlassApp(
        navigatorKey: navigator,
        builder: (context, child) =>
            Directionality(textDirection: words, child: child!),
        home: home ?? page('First', tabs: true),
      ),
    );
    await t.pumpAndSettle();
  }

  void push({bool tabs = false, bool fullscreenDialog = false}) =>
      navigator.currentState!.push(
        GlassPageRoute<void>(
          fullscreenDialog: fullscreenDialog,
          builder: (_) => page('Second', tabs: tabs),
        ),
      );
  // How much of a tab bar lies over the pages; null where none does.
  double? over() => BarFlight.of(navigator.currentState!).tabs;
  // A tab's name; the chosen one's lies under the lens once more.
  Finder tab(String name) => find.text(name).first;
  double x(WidgetTester t, String words) => t.getCenter(find.text(words)).dx;
  Future<void> beats(WidgetTester t, int n) async {
    for (var i = 0; i < n; i++) {
      await t.pump(beat);
    }
  }

  // How many points of [at] are dark, as its words are.
  int inked(Seen page, Rect at) => [
    for (var y = at.top; y < at.bottom; y++)
      for (var x = at.left; x < at.right; x++)
        if (page.at(Offset(x, y)) < 110) 1,
  ].length;

  for (final words in TextDirection.values) {
    testWidgets('it fades where it stands as a page comes, ${words.name}', (
      t,
    ) async {
      await open(t, words: words);
      final stood = t.getRect(tab('Today'));
      expect(over(), isNull);
      push();
      await beats(t, 3);
      final first = over()!;
      expect(first, inExclusiveRange(0, 1));
      expect(x(t, 'First'), isNot(wide / 2), reason: 'its page moves');
      expect(t.getRect(tab('Today')), rectMoreOrLessEquals(stood));
      await beats(t, 2);
      expect(over(), lessThan(first));
      await beats(t, 5);
      expect(over(), 0, reason: 'gone after a tenth of a second');
      expect((x(t, 'Second') - wide / 2).abs(), greaterThan(2));
      await t.pumpAndSettle();
      expect(over(), isNull);

      navigator.currentState!.pop();
      await beats(t, 2);
      for (var i = 0; i < 20; i++) {
        expect(over(), 1);
        expect(t.getRect(tab('Today')), rectMoreOrLessEquals(stood));
        await t.pump(beat);
      }
      await t.pumpAndSettle();
      expect(over(), isNull);
      expect(t.getRect(tab('Today')), stood);
    });
  }

  testWidgets('one with a search field beside its tabs does too', (t) async {
    await open(
      t,
      home: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Stack(children: [bar(0, const GlassSearchTab.field())]),
      ),
    );
    final search = find.bySemanticsLabel('Search'), stood = t.getRect(search);
    push();
    await beats(t, 3);
    expect(over(), inExclusiveRange(0, 1));
    expect(t.getRect(search), rectMoreOrLessEquals(stood));
    await t.pumpAndSettle();
    navigator.currentState!.pop();
    await beats(t, 4);
    expect(over(), 1);
    expect(t.getRect(search), rectMoreOrLessEquals(stood));
    await t.tapAt(stood.center);
    await t.pumpAndSettle();
    expect(chosen, [4]);
  });

  testWidgets('its words are drawn where the bar stands, and only there', (
    t,
  ) async {
    await open(t);
    final at = t.getRect(tab('More')), rest = await see(t);
    final all = inked(rest, at),
        // Of the names that lie on the plain glass.
        row = Rect.fromLTRB(
          t.getRect(tab('Places')).left,
          at.top,
          381,
          at.bottom,
        );
    expect(all, greaterThan(20));
    push();
    await beats(t, 2);
    expect(inked(await see(t), at), lessThan(all));
    await t.pumpAndSettle();
    expect(inked(await see(t), row), 0);
    navigator.currentState!.pop();
    await beats(t, 2);
    for (var i = 0; i < 3; i++) {
      final now = await see(t);
      expect(inked(now, at), all);
      expect(inked(now, row), inked(rest, row));
      await beats(t, 4);
    }
    await t.pumpAndSettle();
    expect(inked(await see(t), row), inked(rest, row));
  });

  testWidgets('it takes a finger as soon as its page comes back', (t) async {
    await open(t);
    final at = t.getCenter(tab('Friends'));
    push();
    await beats(t, 3);
    await t.tapAt(at);
    await t.pumpAndSettle();
    expect(chosen, isEmpty, reason: 'on its way out it takes none');
    navigator.currentState!.pop();
    await beats(t, 4);
    expect((x(t, 'First') - wide / 2).abs(), greaterThan(10));
    await t.tapAt(at);
    await beats(t, 1);
    expect(chosen, [2]);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('under a finger it is there, and goes if the page stays', (
    t,
  ) async {
    await open(t);
    push();
    await t.pumpAndSettle();
    for (final (way, goes) in const [(120.0, false), (260.0, true)]) {
      final finger = await t.startGesture(const Offset(2, 430));
      for (var x = 0.0; x < way; x += 10) {
        await finger.moveBy(const Offset(10, 0));
        await t.pump(beat);
      }
      expect(over(), 1);
      await t.tapAt(t.getCenter(tab('Friends')), pointer: 7);
      expect(chosen, isEmpty, reason: 'the page under a finger is not back');
      // It rests before it lets go, so that nothing is thrown.
      await t.pump(const Duration(milliseconds: 300));
      await finger.up();
      await beats(t, 2);
      expect(over(), 1);
      if (!goes) {
        var fades = false;
        for (var i = 0; i < 60 && over() != null; i++) {
          await t.pump(beat);
          if (over() case final there?) {
            fades = fades || there > 0 && there < 1;
          }
        }
        expect(fades, isTrue);
        expect(x(t, 'Second'), wide / 2);
      }
      await t.pumpAndSettle();
      expect(over(), isNull);
      expect(find.text('Second'), goes ? findsNothing : findsOneWidget);
    }
  });

  testWidgets('a finger that catches a page on its way in has it at once', (
    t,
  ) async {
    await open(t);
    push();
    await beats(t, 16);
    expect(over(), 0);
    final finger = await t.startGesture(const Offset(2, 430));
    for (var i = 0; i < 12; i++) {
      await finger.moveBy(const Offset(10, 0));
      await t.pump(beat);
      if (i > 1) expect(over(), 1, reason: 'move $i');
    }
    await beats(t, 40);
    expect(over(), 1);
    await finger.moveBy(const Offset(200, 0));
    await t.pump(const Duration(milliseconds: 300));
    await finger.up();
    await t.pumpAndSettle();
    expect(over(), isNull);
    expect(find.text('Second'), findsNothing);
    expect(t.getRect(tab('Today')).left, greaterThan(21));
  });

  testWidgets('a page that has it too keeps it in its place', (t) async {
    await open(t);
    final stood = t.getRect(tab('Today')),
        at = t.getRect(tab('More')),
        all = inked(await see(t), at);
    push(tabs: true);
    await beats(t, 3);
    for (var i = 0; i < 4; i++) {
      expect(over(), 1);
      expect(inked(await see(t), at), all);
      await beats(t, 4);
    }
    await t.tapAt(t.getCenter(find.text('Places').last));
    await t.pumpAndSettle();
    expect(chosen, [1]);
    expect(over(), isNull);
    navigator.currentState!.pop();
    await beats(t, 4);
    expect(over(), 1);
    await t.pumpAndSettle();
    expect(t.getRect(tab('Today')), stood);
  });

  testWidgets('one over a Navigator of its own stays on all of its pages', (
    t,
  ) async {
    final opened = <GlassPage<void>>[];
    late StateSetter set;
    var at = 0;
    await open(
      t,
      home: StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return Stack(
            children: [
              Navigator(
                pages: [
                  GlassPage(
                    key: const ValueKey('tab'),
                    child: page(['First', 'Other'][at]),
                  ),
                  ...opened,
                ],
                onDidRemovePage: (page) =>
                    opened.removeWhere((it) => it.key == page.key),
              ),
              bar(at),
            ],
          );
        },
      ),
    );
    final stood = t.getRect(tab('Today'));
    set(
      () => opened.add(
        GlassPage(key: const ValueKey('second'), child: page('Second')),
      ),
    );
    await beats(t, 6);
    expect(over(), isNull);
    expect((x(t, 'First') - wide / 2).abs(), greaterThan(2));
    expect(t.getRect(tab('Today')), stood);
    await t.tap(tab('Places'));
    await t.pumpAndSettle();
    expect(chosen, [1]);
    expect(find.text('Second'), findsOneWidget);
    // The app shows the other tab, and a finger takes the opened page back.
    set(() => at = 1);
    await t.pumpAndSettle();
    await t.timedDragFrom(
      const Offset(2, 430),
      const Offset(300, 0),
      const Duration(milliseconds: 200),
    );
    await t.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.text('Other'), findsOneWidget);
    expect(t.getRect(tab('Today')).top, stood.top);
    // A page over the Navigator and the bar hides it.
    push();
    await beats(t, 4);
    expect(over(), inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(find.text('Today'), findsNothing);
  });

  testWidgets('it goes with its page where that does not slide', (t) async {
    await open(t);
    push(fullscreenDialog: true);
    await beats(t, 5);
    expect(over(), isNull);
    await t.pumpAndSettle();
    navigator.currentState!.pop();
    await beats(t, 5);
    expect(over(), isNull);
    await t.pumpAndSettle();
  });

  testWidgets('with Reduce Motion it stays over the pages as ever', (t) async {
    await open(t, reduceMotion: true);
    push();
    await beats(t, 3);
    expect(over(), isNotNull);
    await t.pumpAndSettle();
    navigator.currentState!.pop();
    await beats(t, 5);
    expect(over(), 1);
    await t.pumpAndSettle();
  });

  testWidgets('its page may take it away on the way', (t) async {
    final there = ValueNotifier(true);
    addTearDown(there.dispose);
    await open(
      t,
      home: ValueListenableBuilder(
        valueListenable: there,
        builder: (_, tabs, _) => page('First', tabs: tabs),
      ),
    );
    push();
    await t.pumpAndSettle();
    navigator.currentState!.pop();
    await beats(t, 5);
    there.value = false;
    await beats(t, 5);
    expect(t.takeException(), isNull);
    await t.pumpAndSettle();
    there.value = true;
    await t.pumpAndSettle();
    push();
    await beats(t, 3);
    await t.pumpWidget(const SizedBox());
    expect(t.takeException(), isNull);
  });
}
