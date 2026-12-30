// A pattern that is drawn once and repeated looks as if it were drawn all over.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _white = Color(0xFFFFFFFF);
const _ink = Color(0xFF8A2030);

Future<Uint8List> _shot(void Function(Canvas canvas) paint) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(3)
    ..drawColor(_white, BlendMode.src);
  paint(canvas);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(180, 180);
  final data = (await image.toByteData())!;
  image.dispose();
  picture.dispose();
  return data.buffer.asUint8List();
}

void main() {
  const area = Rect.fromLTWH(2, 4, 54, 48);

  test('dots on whole pixels are where the canvas puts them', () async {
    // Reaching past the edges of what is repeated.
    final right = await _shot((canvas) {
      canvas.clipRect(area);
      for (var y = 0; y < 10; y++) {
        for (var x = 0; x < 10; x++) {
          canvas.drawCircle(
            area.topLeft + Offset(x * 6.0, y * 6.0),
            2.2,
            Paint()..color = _ink,
          );
        }
      }
    });
    final tiled = await _shot(
      (canvas) => (canvas..translate(area.left, area.top)).drawRect(
        Offset.zero & area.size,
        Paint()
          ..colorFilter = const ColorFilter.mode(_ink, BlendMode.srcIn)
          ..shader = tileShader(
            'dots',
            size: const Size.square(6),
            pixelRatio: 3,
            draw: (canvas) =>
                canvas.drawCircle(Offset.zero, 2.2, Paint()..color = _white),
          ),
      ),
    );
    var worst = 0;
    for (var i = 0; i < right.length; i++) {
      final d = (right[i] - tiled[i]).abs();
      if (d > worst) worst = d;
    }
    expect(worst, lessThan(4));
  });

  test(
    'square specks between two pixels stay sharp, or are smoothed',
    () async {
      Future<int> between(FilterQuality quality) async {
        final shot = await _shot(
          (canvas) =>
              (canvas..translate(area.left + 0.17, area.top + 0.17)).drawRect(
                const Rect.fromLTWH(1, 1, 40, 40),
                Paint()
                  ..shader = tileShader(
                    'specks',
                    size: const Size.square(6),
                    pixelRatio: 3,
                    filterQuality: quality,
                    draw: (canvas) => canvas.drawRect(
                      const Rect.fromLTWH(2, 2, 1, 1),
                      Paint()..color = const Color(0xFF000000),
                    ),
                  ),
              ),
        );
        // Pixels that are neither paper nor ink.
        return [
          for (var i = 0; i < shot.length; i += 4)
            if (shot[i] > 8 && shot[i] < 247) i,
        ].length;
      }

      expect(await between(FilterQuality.none), 0);
      expect(await between(FilterQuality.low), greaterThan(0));
    },
  );

  test('it is drawn once for a key, a size and a screen', () {
    var drawn = 0;
    void ask(Object key, {double side = 8, double pixelRatio = 2}) =>
        tileShader(
          key,
          size: Size.square(side),
          pixelRatio: pixelRatio,
          draw: (canvas) => drawn++,
        );
    // Nine times over: itself, and what comes in from each side.
    ask(('once', 1));
    expect(drawn, 9);
    for (var i = 0; i < 5; i++) {
      ask(('once', 1));
    }
    expect(drawn, 9);
    ask(('once', 2));
    ask(('once', 1), side: 9);
    ask(('once', 1), pixelRatio: 3);
    expect(drawn, 36);
  });

  test('one in use stays, however many others come and go', () {
    var drawn = 0;
    for (var i = 0; i < 200; i++) {
      tileShader(
        'stays',
        size: const Size.square(4),
        draw: (canvas) => drawn++,
      );
      tileShader(('goes', i), size: const Size.square(4), draw: (canvas) {});
    }
    expect(drawn, 9);
  });

  test('a period that is no whole number of pixels is kept', () async {
    // 5.1 px are 15.3 on this screen: after ten the drift would be three.
    final tiled = await _shot(
      (canvas) => canvas.drawRect(
        const Rect.fromLTWH(0, 0, 60, 60),
        Paint()
          ..shader = tileShader(
            'fraction',
            size: const Size(5.1, 60),
            pixelRatio: 3,
            draw: (canvas) => canvas.drawRect(
              const Rect.fromLTWH(1, 0, 2, 60),
              Paint()..color = const Color(0xFF000000),
            ),
          ),
      ),
    );
    int at(double x) => tiled[(90 * 180 + (x * 3).floor()) * 4];
    for (var i = 0; i < 11; i++) {
      expect(at(i * 5.1 + 2), lessThan(20), reason: 'the $i. line');
      expect(at(i * 5.1 + 4.2), greaterThan(235), reason: 'beside the $i.');
    }
  });
}
