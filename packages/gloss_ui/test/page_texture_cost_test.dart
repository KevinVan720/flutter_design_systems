// A page of brushed metal or linen has thousands of lines. A browser draws lines one by
// one, so they are one draw, and what moves on the page doesn't draw them anew.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  for (final (name, texture, draws) in [
    ('pinstripes', GlossPageTexture.pinstripes(), 1),
    ('brushed metal', GlossPageTexture.brushed, 2),
    ('linen', GlossPageTexture.linen, 2),
  ]) {
    testWidgets('$name is drawn at once, and once', (tester) async {
      final moved = ValueNotifier(0);
      addTearDown(moved.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: texture.page(
            const Color(0xFFF2F2F0),
            CustomPaint(painter: _Moving(moved), size: Size.infinite),
          ),
        ),
      );
      final page = find.byType(DecoratedBox).first;
      final drawn = <Symbol>[];
      expect(
        page,
        paints..everything((method, arguments) {
          if (method.toString().contains('"draw')) drawn.add(method);
          return true;
        }),
      );
      expect(drawn, [for (var i = 0; i < draws; i++) #drawVertices]);

      final box = tester.renderObject(page);
      moved.value++;
      expect(box.debugNeedsPaint, isFalse);
    });
  }
}

class _Moving extends CustomPainter {
  _Moving(ValueNotifier<int> moved) : super(repaint: moved);

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_Moving old) => false;
}
