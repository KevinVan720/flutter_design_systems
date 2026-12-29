// The bars printed across a page (TermThemeData.pagePattern): in their
// colour, on the grid's lines, under what stands on the page and with it as it
// scrolls; none unless a theme asks.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'support/painted.dart';

const _bar = Color(0xFFDDE8D4);
const _frame = ValueKey('frame');
const _size = Size(400, 600);

TermThemeData _theme({bool bars = true}) => TermThemeData.light().copyWith(
  grid: const TermGrid(fontSize: 16, lineHeight: 24),
  pagePattern: bars ? const TermPagePattern(color: _bar) : null,
);

Future<void> _show(
  WidgetTester tester,
  Widget page, {
  bool bars = true,
  double statusBar = 0,
}) async {
  tester.view
    ..physicalSize = _size
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: statusBar)
    ..viewPadding = FakeViewPadding(top: statusBar);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _frame,
      child: TermApp(
        theme: _theme(bars: bars),
        brightness: Brightness.light,
        debugShowCheckedModeBanner: false,
        home: page,
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

// The heights at which a bar begins in the column [x].
Future<List<int>> _barsAt(WidgetTester tester, int x) async {
  final pixels = await paintedPixels(tester, find.byKey(_frame));
  bool bar(int y) {
    final i = (y * _size.width.round() + x) * 4;
    return pixels[i] == 0xDD && pixels[i + 1] == 0xE8 && pixels[i + 2] == 0xD4;
  }

  return [
    for (var y = 0; y < _size.height; y++)
      if (bar(y) && (y == 0 || !bar(y - 1))) y,
  ];
}

// A list with no words, whose rows would hide no bar.
Widget _list(ScrollController controller, {bool reverse = false}) =>
    ListView.builder(
      controller: controller,
      reverse: reverse,
      padding: EdgeInsets.zero,
      itemExtent: 48,
      itemCount: 60,
      itemBuilder: (context, i) => const SizedBox(),
    );

void main() {
  testWidgets('a plain page has none; one with a pattern has a bar a line '
      'high after two lines', (tester) async {
    await _show(tester, const SizedBox.expand(), bars: false);
    expect(await _barsAt(tester, 200), isEmpty);
    await _show(tester, const SizedBox.expand());
    expect(await _barsAt(tester, 200), [for (var y = 48; y < 600; y += 72) y]);
  });

  testWidgets('the lines are counted from under the status bar', (
    tester,
  ) async {
    await _show(tester, const SizedBox.expand(), statusBar: 62);
    final bars = await _barsAt(tester, 200);
    expect(bars, contains(62 + 48));
    expect(bars.first, 62 + 48 - 72 < 0 ? 0 : 62 + 48 - 72);
  });

  testWidgets('each list moves the bars under it, and only those', (
    tester,
  ) async {
    final one = ScrollController(), other = ScrollController();
    addTearDown(one.dispose);
    addTearDown(other.dispose);
    await _show(
      tester,
      TermScaffold(
        body: Row(
          children: [
            Expanded(child: _list(one)),
            Expanded(child: _list(other)),
          ],
        ),
      ),
    );
    one.jumpTo(10);
    await tester.pump();
    expect((await _barsAt(tester, 100)).take(2), [38, 110]);
    expect((await _barsAt(tester, 300)).take(2), [48, 120]);
    other.jumpTo(80);
    await tester.pump();
    expect((await _barsAt(tester, 100)).take(2), [38, 110]);
    expect((await _barsAt(tester, 300)).take(2), [40, 112]);
    one.jumpTo(0);
    await tester.pump();
    expect((await _barsAt(tester, 100)).take(2), [48, 120]);
  });

  testWidgets('a list that runs from its end, and one inside pages side by '
      'side, move theirs too', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await _show(tester, _list(scroll, reverse: true));
    scroll.jumpTo(10);
    await tester.pump();
    expect((await _barsAt(tester, 200)).take(3), [0, 58, 130]);

    final inside = ScrollController();
    addTearDown(inside.dispose);
    await _show(tester, PageView(children: [_list(inside)]));
    inside.jumpTo(10);
    await tester.pump();
    expect((await _barsAt(tester, 200)).take(2), [38, 110]);
  });

  testWidgets('a list inside a page moves with the page and by itself', (
    tester,
  ) async {
    final page = ScrollController(), inside = ScrollController();
    addTearDown(page.dispose);
    addTearDown(inside.dispose);
    await _show(
      tester,
      ListView(
        controller: page,
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 240,
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(width: 200, child: _list(inside)),
            ),
          ),
          const SizedBox(height: 2000),
        ],
      ),
    );
    page.jumpTo(10);
    inside.jumpTo(4);
    await tester.pump();
    expect((await _barsAt(tester, 100)).take(2), [34, 106]);
    expect((await _barsAt(tester, 300)).take(2), [38, 110]);
  });

  testWidgets('bars moved by a list go with it when it is taken away', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    late StateSetter set;
    var there = true;
    await _show(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return RepaintBoundary(
            child: there ? _list(scroll) : const SizedBox.expand(),
          );
        },
      ),
    );
    scroll.jumpTo(10);
    await tester.pump();
    expect((await _barsAt(tester, 200)).take(2), [38, 110]);
    set(() => there = false);
    await tester.pump();
    await tester.pump();
    expect((await _barsAt(tester, 200)).take(2), [48, 120]);
  });

  testWidgets('the page under another keeps its bars to itself', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    late BuildContext context;
    await _show(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return _list(scroll);
        },
      ),
    );
    scroll.jumpTo(10);
    await tester.pump();
    // One of the app's own, with no ground.
    unawaited(
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect((await _barsAt(tester, 200)).take(2), [48, 120]);
  });

  testWidgets('a dialog covers the bars', (tester) async {
    late BuildContext context;
    await _show(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox.expand();
        },
      ),
    );
    unawaited(
      showTermDialog<void>(
        context: context,
        builder: (_) => const TermDialog(
          key: ValueKey('dialog'),
          title: Text('Delete it?'),
          content: SizedBox(width: 200, height: 300),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final box = tester
        .getRect(find.byKey(const ValueKey('dialog')))
        .deflate(40);
    final pixels = await paintedPixels(tester, find.byKey(_frame));
    int at(double y) =>
        pixels[(y.round() * 400 + box.center.dx.round()) * 4 + 2];
    expect({
      for (var y = box.top + 2; y < box.bottom - 2; y++) at(y),
    }, hasLength(1));
  });

  testWidgets('a style with bars keeps what is typed on the page', (
    tester,
  ) async {
    const field = Align(child: SizedBox(width: 300, child: TermTextField()));
    await _show(tester, field, bars: false);
    await tester.enterText(find.byType(EditableText), 'slipway');
    await _show(tester, field);
    expect(find.text('slipway'), findsOneWidget);
  });

  test('the pattern lerps, copies and compares', () {
    const one = TermPagePattern(color: _bar);
    expect(TermPagePattern.none.isNone, isTrue);
    expect(TermThemeData.light().pagePattern, TermPagePattern.none);
    expect(one.copyWith(gap: 1), isNot(one));
    expect(one.copyWith(), one);
    expect(TermPagePattern.lerp(TermPagePattern.none, one, 1), one);
    final half = TermPagePattern.lerp(TermPagePattern.none, one, 0.5);
    expect(half.color.a, closeTo(0.5, 0.01));
    expect(half.color.r, one.color.r);
    expect(TermPagePattern.lerp(one, TermPagePattern.none, 1).isNone, isTrue);
    final theme = TermThemeData.light().copyWith(pagePattern: one);
    expect(theme, isNot(TermThemeData.light()));
    expect(TermThemeData.lerp(theme, theme, 0.5).pagePattern, one);
  });
}
