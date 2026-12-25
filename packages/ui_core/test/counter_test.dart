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
