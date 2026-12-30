// How many shader programs a browser compiles for a clip that comes to lie at many
// places. Run it with `flutter test --platform chrome test/clip_programs_test.dart`.
@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

int _linked = 0;

/// Counts the programs that WebGL links from now on.
void _count() {
  final gl = globalContext['WebGL2RenderingContext'] as JSObject?;
  if (gl == null) return;
  final on = gl['prototype']! as JSObject;
  final link = on['linkProgram']! as JSFunction;
  on['linkProgram'] = ((JSObject self, JSObject program) {
    _linked++;
    link.callAsFunction(self, program);
  }).toJSCaptureThis;
}

/// How many programs a box takes in a clip of [outline], drawn at a hundred places.
int _programs(RRect Function(RRect box) outline) {
  final random = math.Random(4), before = _linked;
  for (var i = 0; i < 100; i++) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder, const Rect.fromLTWH(0, 0, 1206, 1800))
      ..scale(3)
      ..translate(random.nextDouble(), random.nextDouble() * 200)
      ..clipRRect(
        outline(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(16, 40.3, 370, 313),
            Radius.circular(8 + i % 5 * 2.6),
          ),
        ),
      )
      ..drawRect(
        const Rect.fromLTWH(0, 0, 200, 200),
        Paint()..color = const Color(0xFF203050),
      );
    final picture = recorder.endRecording();
    picture.toImageSync(1206, 1800).dispose();
    picture.dispose();
  }
  return _linked - before;
}

void main() {
  setUpAll(_count);

  test('a clip that is always cut alike takes one program', () {
    // The clear canvas has one of its own.
    _programs((box) => RRect.fromRectAndRadius(box.outerRect, Radius.zero));
    expect(_linked, greaterThan(0), reason: 'this browser draws without WebGL');
    expect(_programs(RawClipRRect.outlineOf), 1);
  });

  test('a plain one takes another where it lies between two pixels', () {
    expect(_programs((box) => box), greaterThan(0));
  });
}
