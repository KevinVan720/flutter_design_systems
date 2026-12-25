// A number whose places change, told apart from the end.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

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

void main() {
  Widget counter(num value) => _host(
    RawCounter(
      value: value,
      format: (n) => '$n',
      transitionBuilder: (context, details, isUp, child) =>
          FadeTransition(opacity: details.presence, child: child),
    ),
  );

  testWidgets('only the places that change move', (tester) async {
    await tester.pumpWidget(counter(128));
    await tester.pumpWidget(counter(129));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('8'), findsOne);
    expect(find.text('9'), findsOne);
    expect(find.byType(FadeTransition), findsNWidgets(2));
    await tester.pumpAndSettle();
    expect(find.text('8'), findsNothing);
  });

  testWidgets('places come and go at the front', (tester) async {
    double width() => tester.getSize(find.byType(RawCounter)).width;
    await tester.pumpWidget(counter(99));
    expect(width(), 20);
    await tester.pumpWidget(counter(100));
    await tester.pumpAndSettle();
    expect(width(), 30);
    await tester.pumpWidget(counter(7));
    await tester.pumpAndSettle();
    expect(width(), 10);
  });

  testWidgets('a letter on its way knows its place', (tester) async {
    final seen = <(int, String, bool)>{};
    Widget counter(num value) => _host(
      RawCounter(
        value: value,
        format: (n) => n < 1000 ? '$n' : '${n ~/ 1000},${'$n'.substring(1)}',
        transitionBuilder: (context, details, isUp, child) {
          seen.add((details.place, details.letter, details.isLeaving));
          return FadeTransition(opacity: details.presence, child: child);
        },
      ),
    );
    await tester.pumpWidget(counter(984));
    await tester.pumpWidget(counter(1284));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    expect(seen, {
      (2, '9', true),
      (2, '2', false),
      (3, '', true),
      (3, ',', false),
      (4, '', true),
      (4, '1', false),
    });
    await tester.pumpAndSettle();
  });

  testWidgets('a piece knows its turn among those that change', (tester) async {
    final seen = <(int, int, int)>{};
    Widget counter(String text, num value) => _host(
      RawCounter(
        value: value,
        format: (_) => text,
        transitionBuilder: (context, details, isUp, child) {
          seen.add((details.place, details.order, details.changes));
          return FadeTransition(opacity: details.presence, child: child);
        },
      ),
    );
    await tester.pumpWidget(counter('8 h 45 m', 525));
    await tester.pumpWidget(counter('12 h 49 m', 769));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 30));
    // The 1 comes, the 8 and the 5 change; the units stand.
    expect(seen, {(8, 0, 3), (7, 1, 3), (2, 2, 3)});
    await tester.pumpAndSettle();
  });

  testWidgets('the letters of a word are one piece', (tester) async {
    Widget counter(num value, String unit) => _host(
      RawCounter(
        value: value,
        format: (n) => '$n $unit',
        transitionBuilder: (context, details, isUp, child) =>
            FadeTransition(opacity: details.presence, child: child),
      ),
    );
    await tester.pumpWidget(counter(1, 'ساعة'));
    expect(find.text('ساعة'), findsOne);
    await tester.pumpWidget(counter(2, 'ساعة'));
    await tester.pump(const Duration(milliseconds: 30));
    // The number alone changes.
    expect(find.byType(FadeTransition), findsNWidgets(2));
    await tester.pumpAndSettle();
  });

  // Each text, and its pieces from left to right.
  const ltr = TextDirection.ltr, rtl = TextDirection.rtl;
  for (final (direction, text, pieces) in [
    (ltr, '15 h 45 m', ['1', '5', ' ', 'h', ' ', '4', '5', ' ', 'm']),
    (rtl, '١٥ س ٤٥ د', ['د', ' ', '٤', '٥', ' ', 'س', ' ', '١', '٥']),
    (rtl, '3 שע׳ 9 דק׳', ['׳', 'דק', ' ', '9', ' ', '׳', 'שע', ' ', '3']),
    (rtl, '09:45', ['0', '9', ':', '4', '5']),
    (rtl, '1,284.50', ['1', ',', '2', '8', '4', '.', '5', '0']),
    // As `intl` writes a minus and a percent sign in Arabic.
    (rtl, '\u{200e}-12\u{200e}%\u{200e}', ['-', '1', '2', '%']),
    (rtl, '45 ساعة', ['ساعة', ' ', '4', '5']),
    (ltr, '-12 %', ['-', '1', '2', ' ', '%']),
    (rtl, '12 €', ['€', ' ', '1', '2']),
  ]) {
    testWidgets('$text stands as in a sentence, ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          direction: direction,
          RawCounter(
            value: 1,
            format: (_) => text,
            transitionBuilder: (context, details, isUp, child) => child,
          ),
        ),
      );
      final shown = [
        for (final piece in find.byType(Text).evaluate())
          (
            (piece.widget as Text).data!,
            tester.getTopLeft(find.byWidget(piece.widget)).dx,
          ),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      expect([for (final (piece, _) in shown) piece], pieces);

      // Where a plain text has them.
      final from = tester.getTopLeft(find.byType(RawCounter)).dx;
      final whole = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(fontSize: 10, height: 1),
        ),
        textDirection: direction,
      )..layout();
      addTearDown(whole.dispose);
      for (final (piece, left) in shown) {
        if (piece.allMatches(text).length > 1) continue;
        final start = text.indexOf(piece);
        final box = whole
            .getBoxesForSelection(
              TextSelection(
                baseOffset: start,
                extentOffset: start + piece.length,
              ),
            )
            .first;
        expect(left - from, moreOrLessEquals(box.left, epsilon: .5));
      }
    });
  }

  testWidgets('a number with no format keeps its minus before it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        direction: rtl,
        RawCounter(
          value: -5,
          transitionBuilder: (context, details, isUp, child) => child,
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('-')).dx,
      lessThan(tester.getTopLeft(find.text('5')).dx),
    );
  });

  testWidgets('from right to left a place comes and goes at the front', (
    tester,
  ) async {
    Widget counter(num hours) => _host(
      direction: rtl,
      RawCounter(
        value: hours,
        format: (n) => n == 0 ? '45 דק' : '$n שע 45 דק',
        transitionBuilder: (context, details, isUp, child) =>
            FadeTransition(opacity: details.presence, child: child),
      ),
    );
    await tester.pumpWidget(counter(0));
    await tester.pumpWidget(counter(3));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('שע')).dx,
      greaterThan(tester.getTopLeft(find.text('דק')).dx),
    );
    await tester.pumpWidget(counter(0));
    await tester.pump(const Duration(milliseconds: 60));
    // On its way out it stays where it stood.
    expect(
      tester.getTopLeft(find.text('שע')).dx,
      greaterThan(tester.getTopLeft(find.text('דק')).dx),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('the width can move on its own motion', (tester) async {
    Widget counter(num value, RawMotion? width) => _host(
      RawCounter(
        value: value,
        widthMotion: width,
        transitionBuilder: (context, details, isUp, child) =>
            FadeTransition(opacity: details.presence, child: child),
      ),
    );
    Future<double> grown(RawMotion? width) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(counter(99, width));
      await tester.pumpWidget(counter(100, width));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.byType(FadeTransition), findsWidgets);
      final now = tester.getSize(find.byType(RawCounter)).width;
      await tester.pumpAndSettle();
      return now;
    }

    expect(await grown(null), inExclusiveRange(20, 29));
    expect(await grown(RawMotion.none), 30);
  });

  testWidgets('a screen reader hears the value alone', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(counter(99));
    await tester.pumpWidget(counter(120));
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.bySemanticsLabel('120'), findsOne);
    expect(find.bySemanticsLabel(RegExp(r'^\d$')), findsNothing);
    await tester.pumpAndSettle();
    handle.dispose();
  });
}
