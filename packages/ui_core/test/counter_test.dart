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
