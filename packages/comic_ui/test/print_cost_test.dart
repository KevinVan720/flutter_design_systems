// Comic's ink costs one draw for an outline and one for a tone, however large and however
// rough: a page of them scrolls on a phone's browser.
import 'dart:ui' show PictureRecorder;

import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// What [paint] draws: the calls that put something on the canvas.
List<Symbol> _drawn(void Function(Canvas canvas) paint) {
  final canvas = TestRecordingCanvas();
  paint(canvas);
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName case final name
          when name.toString().contains('"draw'))
        name,
  ];
}

void main() {
  const panel = Rect.fromLTWH(0, 0, 340, 480);

  for (final pen in const [
    ComicPen.brush,
    ComicPen.marker,
    ComicPen.nib,
    ComicPen(kind: ComicPenKind.brush, weight: 3, seed: 2),
  ]) {
    test('an outline in ${pen.kind.name} ${pen.weight} is one net', () {
      final path = Path()
        ..addRRect(RRect.fromRectAndRadius(panel, const Radius.circular(12)));
      expect(
        _drawn(
          (canvas) => pen.paintPath(canvas, path, const Color(0xFF111111), 3),
        ),
        [#drawVertices],
      );
    });
  }

  // The pen's line is flat on the outside of a tight bend, but where it rests.
  test('a marker rounds the points of a jagged balloon', () async {
    final recorder = PictureRecorder();
    ComicPen.marker.paintPath(
      Canvas(recorder)..scale(3),
      const ComicBalloonBorder(
        form: ComicBalloonForm.jagged,
        seed: 3,
      ).getOuterPath(
        const Rect.fromLTWH(10.3, 10.6, 230, 100),
        textDirection: TextDirection.ltr,
      ),
      const Color(0xFF111111),
      3.5,
    );
    final picture = recorder.endRecording();
    final image = picture.toImageSync(780, 390);
    final data = (await image.toByteData())!;
    image.dispose();
    picture.dispose();
    final ink = data.getUint8((141 * 780 + 680) * 4 + 3);
    expect(ink, greaterThan(200));
  });

  for (final (name, screen, draw) in const <(String, ComicScreen, Symbol)>[
    ('dots', ComicDots(), #drawRect),
    ('lines', ComicLines(), #drawVertices),
    ('a crosshatch', ComicCrosshatch(), #drawVertices),
    ('a stipple', ComicStipple(), #drawRect),
  ]) {
    test('a panel of $name is one draw', () {
      expect(
        _drawn(
          (canvas) =>
              screen.paint(canvas, panel, const Color(0xFF111111), dpr: 3),
        ),
        [draw],
      );
    });
  }
}
