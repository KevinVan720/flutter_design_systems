// A list that stays at its end until its reader looks elsewhere.
import 'package:flutter/gestures.dart';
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
  late ScrollController scroll;
  final told = <bool>[];
  setUp(() {
    scroll = ScrollController();
    told.clear();
  });
  tearDown(() => scroll.dispose());

  Widget list(int rows, {bool still = false}) => _host(
    still: still,
    SizedBox(
      width: 200,
      height: 200,
      child: RawFollowEnd(
        controller: scroll,
        onFollowingChanged: told.add,
        builder: (context, details, child) => Stack(
          children: [
            child,
            if (!details.isFollowing)
              GestureDetector(onTap: details.toEnd, child: const Text('back')),
          ],
        ),
        child: ListView(
          controller: scroll,
          children: [
            for (var i = 0; i < rows; i++)
              SizedBox(height: 50, child: Text('row $i')),
          ],
        ),
      ),
    ),
  );
  double left() => scroll.position.extentAfter;

  Future<void> wheel(WidgetTester tester, double by) async {
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getCenter(find.byType(ListView))),
    );
    await tester.sendEventToBinding(pointer.scroll(Offset(0, by)));
    await tester.pump();
  }

  testWidgets('it starts at its end and follows what comes', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    expect(left(), 0);
    await tester.pumpWidget(list(11));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(left(), allOf(greaterThan(0), lessThan(50)), reason: 'on its way');
    await tester.pumpAndSettle();
    expect(left(), 0);
    expect(told, isEmpty);
  });

  testWidgets('one turn of the wheel lets go, and nothing moves then', (
    tester,
  ) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    await wheel(tester, -10);
    expect(told, [false]);
    final at = scroll.offset;
    await tester.pumpWidget(list(20));
    await tester.pumpAndSettle();
    expect(scroll.offset, at);
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(left(), 0);
    expect(told, [false, true]);
    await tester.pumpWidget(list(21));
    await tester.pumpAndSettle();
    expect(left(), 0);
  });

  testWidgets('back at the end by hand, it follows again', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    await wheel(tester, -60);
    await wheel(tester, 80);
    expect(told, [false, true]);
    await tester.pumpWidget(list(12));
    await tester.pumpAndSettle();
    expect(left(), 0);
  });

  testWidgets('a finger on the list holds it still', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    final at = scroll.offset;
    await tester.pumpWidget(list(11));
    await tester.pump(const Duration(milliseconds: 200));
    expect(scroll.offset, at);
    await finger.up();
    await tester.pumpAndSettle();
    expect(left(), 0);
  });

  testWidgets('a mouse dragged over the text lets go', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(40, 0));
    await mouse.up();
    await tester.pump();
    final at = scroll.offset;
    await tester.pumpWidget(list(11));
    await tester.pumpAndSettle();
    expect(scroll.offset, at);
    expect(told, [false]);
  });

  testWidgets('Reduce Motion: at its new end at once', (tester) async {
    await tester.pumpWidget(list(10, still: true));
    await tester.pump();
    await tester.pumpWidget(list(12, still: true));
    await tester.pump();
    expect(left(), 0);
  });

  // Rows that come in on every frame, the text of an answer say.
  for (final frame in [16, 8]) {
    testWidgets('the end stays in view while it grows on every frame of '
        '$frame ms', (tester) async {
      Widget growing(double height) => _host(
        SizedBox(
          width: 200,
          height: 200,
          child: RawFollowEnd(
            controller: scroll,
            motion: const RawMotion.spring(dampingRatio: .95, stiffness: 120),
            builder: (context, details, child) => child,
            child: ListView(
              controller: scroll,
              children: [SizedBox(height: height)],
            ),
          ),
        ),
      );
      var height = 300.0;
      await tester.pumpWidget(growing(height));
      await tester.pump();
      // 400 pixels a second: some twenty lines.
      for (var ms = 0; ms < 3000; ms += frame) {
        height += .4 * frame;
        await tester.pumpWidget(growing(height));
        await tester.pump(Duration(milliseconds: frame));
        expect(left(), lessThan(48), reason: 'after $ms ms');
      }
      await tester.pumpAndSettle();
      expect(left(), 0);
    });
  }

  testWidgets('a mouse wheel lets go of an end that runs ahead', (
    tester,
  ) async {
    await tester.pumpWidget(list(20));
    await tester.pumpAndSettle();
    await tester.pumpWidget(list(24));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    await wheel(tester, -120);
    final at = scroll.offset;
    await tester.pumpWidget(list(28));
    await tester.pumpAndSettle();
    expect(scroll.offset, at);
    expect(told, [false]);
  });
}
