// Rows that come, go and move over, worked out from the list before.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart' show globalRect;

// The part in a bare app, moving or with Reduce Motion.
Widget _host(Widget child, {bool still = false, TextDirection? direction}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 10, height: 1),
          child: Center(child: child),
        ),
      ),
    );

Widget _rows(
  List<String> items, {
  bool still = false,
  double spacing = 0,
  double step = 0,
  Widget Function(BuildContext, String)? builder,
}) => _host(
  still: still,
  SizedBox(
    width: 100,
    child: RawAnimatedRows<String>(
      items: items,
      spacing: spacing,
      step: step,
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 200),
        curve: Curves.linear,
      ),
      itemBuilder:
          builder ?? (context, item) => SizedBox(height: 20, child: Text(item)),
      transitionBuilder: (context, details, child) =>
          FadeTransition(opacity: details.presence, child: child),
    ),
  ),
);

double _height(WidgetTester tester) =>
    tester.getSize(find.byType(RawAnimatedRows<String>)).height;

double _top(WidgetTester tester, String item) =>
    tester.getTopLeft(find.text(item)).dy -
    tester.getTopLeft(find.byType(RawAnimatedRows<String>)).dy;

void main() {
  testWidgets('a screen reader finds a row that moves where it is drawn', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_rows(['a', 'b', 'c']));
    await tester.pumpWidget(_rows(['c', 'a', 'b']));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      for (final item in ['a', 'b', 'c']) {
        final node = tester.getSemantics(find.text(item));
        expect(
          globalRect(node, tester.view.devicePixelRatio).top,
          closeTo(tester.getTopLeft(find.text(item)).dy, .5),
          reason: '$item, frame $i',
        );
      }
    }
    expect(_top(tester, 'c'), 0);
    semantics.dispose();
  });

  testWidgets('a new row opens its room, a missing one closes it', (
    tester,
  ) async {
    await tester.pumpWidget(_rows(['a', 'c'], spacing: 10));
    expect(_height(tester), 50);
    await tester.pumpWidget(_rows(['a', 'b', 'c'], spacing: 10));
    expect(_height(tester), 50, reason: 'no jump');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_height(tester), closeTo(65, 1));
    await tester.pumpAndSettle();
    expect(_height(tester), 80);
    expect(_top(tester, 'c'), 60);
    await tester.pumpWidget(_rows(['b', 'c'], spacing: 10));
    expect(_height(tester), 80, reason: 'no jump');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 199));
    expect(_top(tester, 'b'), closeTo(0, 1), reason: 'no gap left over it');
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    expect(_height(tester), 50);
  });

  testWidgets('rows in a new order go on from where they were', (tester) async {
    await tester.pumpWidget(_rows(['a', 'b', 'c']));
    await tester.pumpWidget(_rows(['c', 'a', 'b']));
    expect(_top(tester, 'c'), closeTo(40, .5));
    expect(_top(tester, 'a'), closeTo(0, .5));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final half = _top(tester, 'c');
    expect(half, allOf(greaterThan(1), lessThan(39)));
    await tester.pumpWidget(_rows(['a', 'b', 'c']));
    expect(_top(tester, 'c'), closeTo(half, .5), reason: 'no jump back');
    await tester.pumpAndSettle();
    expect([for (final i in 'abc'.split('')) _top(tester, i)], [0, 20, 40]);
  });

  testWidgets('an item that comes back turns its row round', (tester) async {
    await tester.pumpWidget(_rows(['a', 'b']));
    final before = tester.element(find.text('a'));
    await tester.pumpWidget(_rows(['b']));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final half = _height(tester);
    await tester.pumpWidget(_rows(['a', 'b']));
    expect(_height(tester), closeTo(half, .5));
    expect(tester.element(find.text('a')), same(before));
    await tester.pumpAndSettle();
    expect(_height(tester), 40);
  });

  testWidgets('many changes at once end as the last list', (tester) async {
    final lists = ['abcd', 'dcba', 'be', 'eabxd', '', 'dab'];
    await tester.pumpWidget(_rows(lists.first.split('')));
    for (final list in lists.skip(1)) {
      await tester.pumpWidget(_rows(list.split('')..remove('')));
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    await tester.pumpAndSettle();
    expect(find.byType(Text), findsNWidgets(3));
    expect([for (final i in 'dab'.split('')) _top(tester, i)], [0, 20, 40]);
  });

  testWidgets('rows open and move in whole steps', (tester) async {
    Widget rows(List<String> items) => _rows(
      items,
      step: 10,
      builder: (context, item) => SizedBox(height: 30, child: Text(item)),
    );
    await tester.pumpWidget(rows(['a', 'b']));
    await tester.pumpWidget(rows(['b', 'c', 'a']));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(_height(tester) % 10, 0);
      expect(_top(tester, 'a') % 10, closeTo(0, 1e-6));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('Reduce Motion: every row in its place at once', (tester) async {
    await tester.pumpWidget(_rows(['a', 'b'], still: true));
    await tester.pumpWidget(_rows(['c', 'b'], still: true));
    expect(_height(tester), 40);
    expect(_top(tester, 'c'), 0);
    expect(_top(tester, 'b'), 20);
    await tester.pump();
    expect(find.text('a'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('Reduce Motion: a row that came in goes again at once', (
    tester,
  ) async {
    Widget rows(List<String> items) => _rows(
      items,
      still: true,
      builder: (context, item) => RawButton(
        semanticLabel: item,
        onPressed: () {},
        builder: (context, states, _) =>
            SizedBox(height: 20, child: Text(item)),
      ),
    );
    await tester.pumpWidget(rows(['a', 'c']));
    await tester.pumpWidget(rows(['a', 'b', 'c']));
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('b'))).requestFocus();
    await tester.pump();
    await tester.pumpWidget(rows(['a', 'c']));
    expect(find.text('b'), findsNothing);
    expect(_height(tester), 40);
    await tester.pump();
    expect(Focus.of(tester.element(find.text('c'))).hasFocus, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('the focus of a row that goes passes to its neighbour', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Widget rows(List<String> items) => _rows(
      items,
      builder: (context, item) => RawButton(
        semanticLabel: item,
        onPressed: () {},
        builder: (context, states, _) =>
            SizedBox(height: 20, child: Text(item)),
      ),
    );
    bool focused(String item) =>
        Focus.of(tester.element(find.text(item))).hasFocus;
    await tester.pumpWidget(rows(['a', 'b', 'c']));
    Focus.of(tester.element(find.text('b'))).requestFocus();
    await tester.pump();
    await tester.pumpWidget(rows(['a', 'c']));
    await tester.pump();
    expect(focused('c'), isTrue);
    expect(find.semantics.byLabel('b'), findsNothing);
    await tester.pumpWidget(rows(['a']));
    await tester.pump();
    expect(focused('a'), isTrue);
    await tester.pumpAndSettle();
    handle.dispose();
  });
}
