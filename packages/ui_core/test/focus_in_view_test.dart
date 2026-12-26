import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _box(String name, {double height = 40, bool autofocus = false}) => Focus(
  autofocus: autofocus,
  debugLabel: name,
  child: SizedBox(height: height, width: 100, child: Text(name)),
);

Widget _inOrder(Widget child) => FocusTraversalGroup(
  policy: ReadingOrderTraversalPolicy(requestFocusCallback: rawFocusInView),
  child: child,
);

Future<void> _tab(WidgetTester tester, {bool back = false}) async {
  if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

String? get _focused => FocusManager.instance.primaryFocus?.debugLabel;

void main() {
  // A window 600 high.
  Future<ScrollPosition> page(
    WidgetTester tester,
    List<Widget> children,
  ) async {
    await tester.pumpWidget(
      harness(
        _inOrder(
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
  }

  testWidgets('Tab scrolls back up to a control above the view, Shift and '
      'Tab down to one below it', (tester) async {
    final position = await page(tester, [
      for (var i = 0; i < 40; i++) _box('$i', autofocus: i == 2),
    ]);
    position.jumpTo(900);
    await _tab(tester);
    expect(_focused, '3');
    expect(position.pixels, 3 * 40 - 12);
    position.jumpTo(0);
    FocusManager.instance.primaryFocus!.unfocus();
    Focus.of(tester.element(find.text('30'))).requestFocus();
    await tester.pump();
    await _tab(tester, back: true);
    expect(_focused, '29');
    expect(position.pixels, 30 * 40 - 600 + 12);
  });

  testWidgets('one it scrolls to stands 12 from the edge, as far as the page '
      'has that much left', (tester) async {
    final position = await page(tester, [
      for (var i = 0; i < 40; i++) _box('$i', autofocus: i == 13),
    ]);
    Rect at(int i) => tester.getRect(find.text('$i'));
    // Down the page.
    for (var i = 14; i < 39; i++) {
      await _tab(tester);
      expect(_focused, '$i');
      if (i > 14) expect(at(i).bottom, 600 - 12);
    }
    await _tab(tester);
    expect(_focused, '39');
    expect(position.pixels, position.maxScrollExtent);
    // And up again.
    position.jumpTo(position.maxScrollExtent);
    for (var i = 38; i > 0; i--) {
      await _tab(tester, back: true);
      expect(_focused, '$i');
      // At the page's end row 25 stands flush with the top, in sight.
      if (i < 25) expect(at(i).top, 12);
    }
    await _tab(tester, back: true);
    expect(_focused, '0');
    expect(position.pixels, 0);
  });

  testWidgets('a control in a page view leaves the pages in place', (
    tester,
  ) async {
    final pages = PageController(initialPage: 1);
    addTearDown(pages.dispose);
    await tester.pumpWidget(
      harness(
        _inOrder(
          PageView(
            controller: pages,
            children: [
              for (final page in ['a', 'b', 'c'])
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _box('$page 1', autofocus: page == 'b'),
                    _box('$page 2'),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await _tab(tester);
    expect(_focused, 'b 2');
    expect(pages.page, 1);
  });

  testWidgets('a control in sight stays where it is', (tester) async {
    final position = await page(tester, [
      for (var i = 0; i < 40; i++) _box('$i', autofocus: i == 2),
    ]);
    position.jumpTo(50);
    for (var i = 3; i < 14; i++) {
      await _tab(tester);
      expect(_focused, '$i');
      expect(position.pixels, 50);
    }
  });

  testWidgets('one longer than the view stays as Flutter brings it in', (
    tester,
  ) async {
    final position = await page(tester, [
      _box('first', autofocus: true),
      _box('long', height: 1500),
      _box('last'),
    ]);
    await _tab(tester);
    expect(_focused, 'long');
    // On the way down its end, on the way up its start.
    expect(position.pixels, 1540 - 600);
    await _tab(tester);
    await _tab(tester, back: true);
    expect(_focused, 'long');
    expect(position.pixels, 40);
  });

  testWidgets('a list in the page comes into view with its row', (
    tester,
  ) async {
    final position = await page(tester, [
      _box('before', autofocus: true),
      SizedBox(
        height: 200,
        child: SingleChildScrollView(
          child: Column(
            children: [for (var i = 0; i < 20; i++) _box('row $i')],
          ),
        ),
      ),
      for (var i = 0; i < 40; i++) _box('$i'),
    ]);
    final list = tester
        .state<ScrollableState>(find.byType(Scrollable).at(1))
        .position;
    list.jumpTo(600);
    position.jumpTo(900);
    Focus.of(tester.element(find.text('row 3'))).requestFocus();
    await tester.pump();
    await _tab(tester);
    expect(_focused, 'row 4');
    expect(list.pixels, 4 * 40 - 12);
    // The list stands at 40, and its first row with it.
    expect(position.pixels, 40);
    expect(tester.getRect(find.text('row 4')).top, 12);
  });

  testWidgets('a tap and a focus an app asks for scroll nothing', (
    tester,
  ) async {
    final position = await page(tester, [
      for (var i = 0; i < 40; i++) _box('$i', autofocus: i == 2),
    ]);
    position.jumpTo(900);
    Focus.of(tester.element(find.text('3'))).requestFocus();
    await tester.pumpAndSettle();
    expect(_focused, '3');
    expect(position.pixels, 900);
  });
}
