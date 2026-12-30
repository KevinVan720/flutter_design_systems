import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material/tick.dart';
import 'theme/theme.dart';

// Not exported.

/// Draws every plain shape the parts paint besides the light once, too faint to
/// be seen, after the first picture stands: on the web a first touch doesn't
/// wait for it then, and neither does the first picture.
class HologramFirstUse extends StatelessWidget {
  /// Draws them over [child].
  const HologramFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does, as [RawDrawAhead.enabled].
  static bool isOn = kIsWeb && !kDebugMode;

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    enabled: isOn,
    pieces: [(_) => const _Fading()],
    windowPieces: [for (final draw in _shapes) (_) => _Shapes(draw)],
    child: child,
  );

  // The browser builds a program for each kind of drawing the first time it
  // meets one. A few a frame, so that none has many.
  static const List<void Function(Canvas canvas, Color ink)> _shapes = [
    _marks,
    _dials,
    _spinners,
    _boxes,
    _clips,
    _films,
    _roundFilms,
    _thumbs,
    _uploads,
    _scrims,
  ];

  // The tick as it checks and unchecks, and the dash. The last frames of an
  // uncheck draw a stub of a tick: a short stroke that never turns in, which
  // takes another program than the long one.
  static void _marks(Canvas canvas, Color ink) {
    for (final t in const [0.005, 0.03, 0.08, 0.2, 0.45, 0.7, 1.0]) {
      canvas.drawPath(hologramTickPath(20, t), hologramTickPaint(20, ink));
    }
    for (final w in const [0.05, 1.0, 5.6]) {
      canvas.drawLine(
        Offset(10 - w, 12),
        Offset(10 + w, 12),
        hologramTickPaint(20, ink),
      );
    }
  }

  // A dial's lit arc at its widths at rest and held, short and long: a long one
  // goes through a larger atlas.
  static void _dials(Canvas canvas, Color ink) {
    const dial = Rect.fromLTWH(0, 0, 144, 144);
    for (final width in const [1.35, 3.0, 5.2, 6.4, 8.5, 10.0]) {
      for (final sweep in const [0.6, 1.6, 2.6, 3.6, 4.7]) {
        canvas.drawPath(
          Path()..addArc(dial, 2.36, sweep),
          _line(ink, width)..strokeJoin = StrokeJoin.round,
        );
      }
    }
  }

  // A spinner's faint ring, and its arc's bloom and core.
  static void _spinners(Canvas canvas, Color ink) {
    const box = Rect.fromLTWH(11, 11, 18, 18);
    canvas.drawCircle(box.center, 9, _line(ink, 2)..strokeCap = StrokeCap.butt);
    for (final (width, sweep) in const [(4.4, 1.1), (2.0, 1.1), (2.0, 4.7)]) {
      canvas.drawArc(box, -1.57, sweep, false, _line(ink, width));
    }
  }

  // Rules, carets, dots, and boxes with round and with long corners.
  static void _boxes(Canvas canvas, Color ink) {
    final fill = Paint()..color = ink;
    canvas
      ..drawRect(const Rect.fromLTWH(0, 0, 40, 1), fill)
      ..drawRect(const Rect.fromLTWH(0.3, 9.3, 20.4, 3.4), fill)
      ..drawRRect(_round(const Rect.fromLTWH(1.5, 14.5, 2, 18), 1), fill)
      ..drawCircle(const Offset(36, 20), 4, fill)
      ..drawRRect(_round(const Rect.fromLTWH(0, 0, 120, 48), 14), fill)
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 6, 60),
          const Radius.elliptical(3, 6),
        ),
        fill,
      )
      ..drawRRect(
        _round(const Rect.fromLTWH(0.5, 0.5, 60, 24), 8),
        _line(ink, 1),
      );
  }

  // A skeleton's scan inside its round corners, and an avatar's circle.
  static void _clips(Canvas canvas, Color ink) {
    final fill = Paint()..color = ink;
    canvas
      ..save()
      ..clipRRect(_round(const Rect.fromLTWH(0, 0, 40, 16), 6))
      ..drawRect(const Rect.fromLTWH(10, 0, 12, 16), fill)
      ..restore()
      ..clipPath(Path()..addOval(const Rect.fromLTWH(0, 0, 24, 24)))
      ..drawRect(const Rect.fromLTWH(0, 0, 24, 24), fill);
  }

  // A plane's film and scan rows: five stops, repeated, on every shape a part
  // lays light on (a mark checked, a dot lit, a share picked).
  static Paint _rows(Color ink) {
    final step = ink.withValues(alpha: math.min(1, ink.a + 1 / 255));
    return Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        const Offset(0, 3),
        [ink, step, step, ink, ink],
        const [0, 0.18, 0.52, 0.7, 1],
        TileMode.repeated,
      );
  }

  static const Rect _film = Rect.fromLTWH(0, 0, 24, 16);
  static final RRect _long = RRect.fromRectAndRadius(
    _film,
    const Radius.elliptical(6, 4),
  );

  static void _films(Canvas canvas, Color ink) => canvas
    ..drawRRect(_round(_film, 4), _rows(ink))
    ..drawRect(_film, _rows(ink));

  static void _roundFilms(Canvas canvas, Color ink) => canvas
    ..drawCircle(const Offset(8, 8), 6, _rows(ink))
    ..drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(24, 0)
        ..lineTo(12, 8)
        ..lineTo(24, 16)
        ..lineTo(0, 16)
        ..close(),
      _rows(ink),
    );

  // A thumb as it moves, longer than wide: its film and the ring round it.
  static void _thumbs(Canvas canvas, Color ink) => canvas
    ..drawOval(_film, _rows(ink))
    ..drawRRect(_long, _rows(ink))
    ..drawOval(_film, _line(ink, 1.5))
    ..drawRRect(_long, _line(ink, 1.5));

  // An upload's dashed frame: short strokes along a box, straight and round its
  // corners.
  static void _uploads(Canvas canvas, Color ink) {
    final frame = Path()
      ..addRRect(_round(const Rect.fromLTWH(2, 2, 36, 24), 7));
    for (final metric in frame.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 4.5), _line(ink, 1.5));
      }
    }
  }

  // A tour's, the page with a round hole, and a dialog's as it fades.
  static void _scrims(Canvas canvas, Color ink) {
    final fill = Paint()..color = ink;
    canvas
      ..drawPath(
        Path()
          ..addRect(const Rect.fromLTWH(0, 0, 60, 40))
          ..addRRect(_round(const Rect.fromLTWH(10, 10, 30, 16), 6))
          ..fillType = PathFillType.evenOdd,
        fill,
      )
      ..saveLayer(null, Paint()..color = const Color(0x80000000))
      ..drawRect(const Rect.fromLTWH(0, 0, 400, 400), fill)
      ..restore();
  }

  static RRect _round(Rect box, double radius) =>
      RRect.fromRectAndRadius(box, Radius.circular(radius));

  static Paint _line(Color ink, double width) => Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;
}

class _Shapes extends StatelessWidget {
  const _Shapes(this.draw);

  final void Function(Canvas canvas, Color ink) draw;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ShapesPainter(
      draw,
      HologramTheme.of(context).colors.room.withAlpha(1),
    ),
  );
}

class _ShapesPainter extends CustomPainter {
  const _ShapesPainter(this.draw, this.ink);

  final void Function(Canvas canvas, Color ink) draw;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    draw(canvas, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShapesPainter old) => old.draw != draw || old.ink != ink;
}

// What fades as one, in a layer of its own: a toast that goes, a hint that comes.
// One drawing alone would need none.
class _Fading extends StatelessWidget {
  const _Fading();

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return Align(
      alignment: Alignment.topLeft,
      child: ColoredBox(
        color: theme.colors.room,
        child: Text('Aa', style: theme.textTheme.body),
      ),
    );
  }
}
