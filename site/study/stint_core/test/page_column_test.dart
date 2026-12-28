// A page that is one column stands in the middle of its room, and a wheel or a
// finger beside it still scrolls what is in it.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  const child = Key('page');

  Future<ScrollController> open(
    WidgetTester tester, {
    bool atStart = false,
    bool runsOn = false,
    double? width = 600,
    VoidCallback? onTap,
  }) async {
    tester.view
      ..physicalSize = const Size(1601, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PageColumn(
          atStart: atStart,
          runsOn: runsOn,
          width: width == null ? null : (_) => width,
          child: SingleChildScrollView(
            key: child,
            controller: controller,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Align(
                child: GestureDetector(
                  onTap: onTap,
                  child: Builder(
                    builder: (context) => ColoredBox(
                      color: const Color(0xFF000000),
                      child: SizedBox(
                        height: 4000,
                        width: PageColumn.widthOf(context) ?? double.infinity,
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
    return controller;
  }

  testWidgets('it is in the middle, on whole pixels, or at the start', (
    tester,
  ) async {
    await open(tester);
    expect(
      tester.getRect(find.byKey(child)),
      const Rect.fromLTWH(500, 0, 600, 800),
    );
    await open(tester, atStart: true);
    expect(tester.getRect(find.byKey(child)).left, 0);
    await open(tester, width: null);
    expect(tester.getRect(find.byKey(child)).width, 1601);
  });

  testWidgets('a page whose bar runs on keeps its room and is told the width', (
    tester,
  ) async {
    await open(tester, runsOn: true);
    expect(tester.getRect(find.byKey(child)).width, 1601);
    expect(tester.getRect(find.byType(ColoredBox)).width, 600);
  });

  testWidgets('a wheel and a finger beside it scroll it, and press nothing', (
    tester,
  ) async {
    var pressed = 0;
    final controller = await open(tester, onTap: () => pressed++);
    for (final beside in const [Offset(100, 400), Offset(1500, 400)]) {
      controller.jumpTo(0);
      final wheel = TestPointer(1, PointerDeviceKind.mouse)..hover(beside);
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, 120)));
      await tester.pump();
      expect(controller.offset, 120);
      await tester.dragFrom(beside, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(250));
      await tester.tapAt(beside);
    }
    expect(pressed, 0);
    await tester.tapAt(const Offset(800, 400));
    expect(pressed, 1);
  });
}
