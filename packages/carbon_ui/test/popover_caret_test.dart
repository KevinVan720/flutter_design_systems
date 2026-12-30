// A popover's caret points at the key that opened it, wherever the popover
// stands: by the pixels between the two.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawPopoverAlign, RawPopoverSide;

void main() {
  const key = ValueKey('key');

  // The middle of what is drawn half way up the caret.
  Future<double> caret(WidgetTester tester, double y) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final (width, bytes) = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData();
      final width = image.width;
      image.dispose();
      return (width, data!);
    }))!;
    final row = y.floor() * width;
    final drawn = [
      for (var x = 0; x < width; x++)
        if (bytes.getUint32((row + x) * 4) != bytes.getUint32(row * 4)) x,
    ];
    expect(drawn, isNotEmpty, reason: 'No caret.');
    expect(drawn.last - drawn.first, lessThan(12));
    return (drawn.first + drawn.last + 1) / 2;
  }

  for (final direction in TextDirection.values) {
    for (final side in [RawPopoverSide.below, RawPopoverSide.above]) {
      testWidgets('${side.name}, ${direction.name}', (tester) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(900, 600);
        addTearDown(tester.view.reset);
        for (final align in RawPopoverAlign.values) {
          // In the middle of the page, and at its ends, where a popover makes
          // way for the window's edge.
          for (final x in [-0.98, 0.0, 0.98]) {
            await tester.pumpWidget(const SizedBox.expand());
            await tester.pumpWidget(
              RepaintBoundary(
                child: CarbonApp(
                  home: Directionality(
                    textDirection: direction,
                    child: Align(
                      alignment: Alignment(x, 0),
                      child: CarbonPopover(
                        width: 300,
                        side: side,
                        align: align,
                        builder: (context, toggle, open) => GestureDetector(
                          key: key,
                          behavior: HitTestBehavior.opaque,
                          onTap: toggle,
                          child: const SizedBox(width: 60, height: 40),
                        ),
                        content: (context, close) => const SizedBox(
                          width: double.infinity,
                          child: Text('A choice of some words'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.tap(find.byKey(key));
            await tester.pumpAndSettle();
            final at = tester.getRect(find.byKey(key));
            expect(
              await caret(
                tester,
                side == RawPopoverSide.below ? at.bottom + 7 : at.top - 7,
              ),
              moreOrLessEquals(at.center.dx, epsilon: 1),
              reason: '${align.name} at $x',
            );
          }
        }
      });
    }
  }
}
