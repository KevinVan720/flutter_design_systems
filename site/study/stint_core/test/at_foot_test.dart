// A talk shorter than its room stands at the foot of it, and slides up to make
// room for what joins it, as a longer one scrolls.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  final scroll = ScrollController();
  tearDownAll(scroll.dispose);

  Future<void> show(
    WidgetTester tester,
    int lines, {
    double room = 400,
    double under = 0,
    bool still = false,
    bool twice = false,
    RawMotion motion = const RawMotion.spring(dampingRatio: 1, stiffness: 300),
  }) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: room,
            child: RawFollowEnd(
              controller: scroll,
              motion: motion,
              builder: (context, _, child) => child,
              child: _Measured(
                twice: twice,
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    controller: scroll,
                    child: StandsAtFoot(
                      room: box.maxHeight,
                      padding: EdgeInsets.only(bottom: under),
                      child: Column(
                        children: [
                          for (var i = 0; i < lines; i++)
                            ColoredBox(
                              key: ValueKey(i),
                              color: const Color(0xFF808080),
                              child: const SizedBox(height: 80, width: 300),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  double top(WidgetTester tester, int line) =>
      tester.getTopLeft(find.byKey(ValueKey(line))).dy;

  testWidgets('what joins it pushes it up', (tester) async {
    await show(tester, 2);
    expect(top(tester, 0), 240);
    await show(tester, 3);
    var before = top(tester, 0);
    expect(before, 240);
    await tester.pump();
    for (var frame = 0; frame < 6; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      final now = top(tester, 0);
      expect(now, lessThan(before));
      expect(now, greaterThan(160));
      expect(top(tester, 2), now + 160);
      before = now;
    }
    await tester.pumpAndSettle();
    expect(top(tester, 0), 160);
  });

  testWidgets('measured in another room first, it is pushed once', (
    tester,
  ) async {
    await show(tester, 2, twice: true);
    expect(top(tester, 0), 240);
    await show(tester, 3, twice: true);
    expect(top(tester, 0), 240);
    await tester.pumpAndSettle();
    expect(top(tester, 0), 160);
  });

  testWidgets('what is past the room is scrolled to', (tester) async {
    await show(tester, 4);
    await show(tester, 6);
    expect(top(tester, 0), 80);
    await tester.pumpAndSettle();
    expect(top(tester, 0), -80);
  });

  testWidgets('it goes with the field at once', (tester) async {
    await show(tester, 2);
    await show(tester, 2, room: 250);
    expect(top(tester, 0), 90);
  });

  testWidgets('on its way up it never goes down', (tester) async {
    // The field gives back 30 as a line of 80 joins.
    await show(tester, 2, room: 250);
    await show(tester, 3, room: 280);
    expect(top(tester, 0), 90);
    await tester.pumpAndSettle();
    expect(top(tester, 0), 40);
    // Or it gives them back a frame later.
    await show(tester, 4, room: 480);
    await tester.pumpAndSettle();
    expect(top(tester, 0), 160);
    await show(tester, 5, room: 480);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    final before = top(tester, 0);
    expect(before, inExclusiveRange(110, 160));
    await show(tester, 5, room: 510);
    expect(top(tester, 0), moreOrLessEquals(before, epsilon: .1));
    await tester.pumpAndSettle();
    expect(top(tester, 0), 110);
  });

  testWidgets('it goes with what the room keeps free under it at once', (
    tester,
  ) async {
    await show(tester, 2, under: 34);
    expect(top(tester, 0), 206);
    await show(tester, 2, under: 14);
    expect(top(tester, 0), 226);
    await show(tester, 2, under: 60);
    expect(top(tester, 0), 180);
    await show(tester, 3, under: 70);
    expect(top(tester, 0), 170);
    await tester.pumpAndSettle();
    expect(top(tester, 0), 90);
  });

  testWidgets('with less motion, or where the list has none, it is there at '
      'once', (tester) async {
    await show(tester, 2, still: true);
    await show(tester, 3, still: true);
    expect(top(tester, 0), 160);
    await show(tester, 2, motion: RawMotion.none);
    await show(tester, 3, motion: RawMotion.none);
    expect(top(tester, 0), 160);
  });

  testWidgets('a finger finds it where it is drawn', (tester) async {
    await show(tester, 2);
    await show(tester, 3);
    final line = tester.renderObject(find.byKey(const ValueKey(1)));
    final hit = tester.hitTestOnBinding(const Offset(400, 390));
    expect(hit.path.any((entry) => entry.target == line), isTrue);
    await tester.pumpAndSettle();
  });
}

/// Lays its child out in no height before it does in its own.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.twice, required super.child});

  final bool twice;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      twice ? _RenderMeasured() : RenderProxyBox();
}

class _RenderMeasured extends RenderProxyBox {
  @override
  void performLayout() {
    child!.layout(constraints.copyWith(minHeight: 0, maxHeight: 0));
    super.performLayout();
  }
}
