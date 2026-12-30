// A page that scrolls is drawn once and moved: a phone's browser has no time to draw
// every line and card of it anew for each step.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';

void main() {
  testWidgets('scrolling a page draws nothing in it anew', (tester) async {
    var drawn = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: InsidePage(
            child: CustomPaint(
              painter: _Counts(() => drawn++),
              size: const Size(400, 3000),
            ),
          ),
        ),
      ),
    );
    expect(drawn, 1);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    for (var i = 1; i < 20; i++) {
      position.jumpTo(i * 7.0);
      await tester.pump();
    }
    expect(position.pixels, 133);
    expect(drawn, 1);
  });
}

class _Counts extends CustomPainter {
  const _Counts(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_Counts old) => true;
}
