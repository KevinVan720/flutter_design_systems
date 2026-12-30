// What every bevel stands on: the device's pixel grid. A browser snaps a box's edges when it paints and Flutter
// doesn't, so a 1 px bevel at a fractional position blurs into two faint lines. `RetroDesktopPixelPaint` is
// `CustomPaint` for this look: it reads where its box really stands on the device (through scroll offsets, layers and
// transforms, which the canvas's own transform doesn't show), and `RetroDesktopPixelGrid` draws its rectangles on whole
// device pixels, at any position, at any scale, on any engine. Don't rely on `isAntiAlias: false`: Impeller ignores it.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Turns the blur of a CSS shadow into the `blurRadius` of a Flutter one.
double retroDesktopBlur(double css) => (css / 2 - .5) / .57735;

/// Paints on whole pixels of the screen, for a [RetroDesktopPixelPaint]. Extend it for a drawing of your own.
abstract class RetroDesktopPixelPainter {
  /// For a class that extends it.
  const RetroDesktopPixelPainter();

  /// Paints on [px].
  void paint(RetroDesktopPixelGrid px, Size size);

  /// Whether it must be painted again after `old`.
  bool shouldRepaint(covariant RetroDesktopPixelPainter old);
}

/// Shows a [painter] behind or in front of [child], on whole pixels of the screen, so that thin lines are sharp.
///
/// ```dart
/// RetroDesktopPixelPaint(painter: painter, child: const SizedBox(width: 80, height: 40))
/// ```
class RetroDesktopPixelPaint extends SingleChildRenderObjectWidget {
  /// Shows [painter].
  const RetroDesktopPixelPaint({
    super.key,
    required this.painter,
    this.foreground = false,
    super.child,
  });

  /// What is painted.
  final RetroDesktopPixelPainter painter;

  /// Whether it is painted in front of [child].
  final bool foreground;
  @override
  RenderRetroDesktopPixelPaint createRenderObject(BuildContext context) =>
      RenderRetroDesktopPixelPaint(
        painter,
        foreground,
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      );
  @override
  void updateRenderObject(
    BuildContext context,
    RenderRetroDesktopPixelPaint renderObject,
  ) {
    renderObject
      ..painter = painter
      ..foreground = foreground
      ..direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RetroDesktopPixelPainter>('painter', painter))
      ..add(
        FlagProperty('foreground', value: foreground, ifTrue: 'foreground'),
      );
  }
}

/// The render object of a [RetroDesktopPixelPaint].
class RenderRetroDesktopPixelPaint extends RenderProxyBox {
  /// Paints on whole pixels, in [direction].
  RenderRetroDesktopPixelPaint(
    this._painter,
    this._foreground, [
    this._direction = TextDirection.ltr,
  ]);
  RetroDesktopPixelPainter _painter;

  /// Whether it is painted from left to right or from right to left.
  TextDirection get direction => _direction;
  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsPaint();
  }

  /// Whether it is painted in front of its child.
  bool get foreground => _foreground;
  bool _foreground;
  set foreground(bool value) {
    if (value == _foreground) return;
    _foreground = value;
    markNeedsPaint();
  }

  /// Sets the painter while painting, without painting again.
  void paintWith(RetroDesktopPixelPainter p) => _painter = p;

  set painter(RetroDesktopPixelPainter next) {
    if (identical(next, _painter)) return;
    final repaint =
        next.runtimeType != _painter.runtimeType ||
        next.shouldRepaint(_painter);
    _painter = next;
    if (repaint) markNeedsPaint();
  }

  void _draw(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    _painter.paint(
      RetroDesktopPixelGrid._(canvas, _deviceTransform(), _ratio(), _direction),
      size,
    );
    canvas.restore();
  }

  Matrix4 _deviceTransform() => getTransformTo(null);

  double _ratio() {
    RenderObject top = this;
    while (top.parent != null) {
      top = top.parent!;
    }
    final ratio = top is RenderView ? top.flutterView.devicePixelRatio : 1.0;
    return ratio <= 0 ? 1 : ratio;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!foreground) _draw(context, offset);
    if (child != null) context.paintChild(child!, offset);
    if (foreground) _draw(context, offset);
  }

  @override
  bool hitTestSelf(Offset position) => child == null;
}

/// The pixels of the screen under [box].
RetroDesktopPixelGrid retroDesktopGridUnder(
  RenderBox box,
  Canvas canvas, [
  TextDirection direction = TextDirection.ltr,
]) {
  RenderObject top = box;
  while (top.parent != null) {
    top = top.parent!;
  }
  final ratio = top is RenderView ? top.flutterView.devicePixelRatio : 1.0;
  return RetroDesktopPixelGrid._(
    canvas,
    box.getTransformTo(null),
    ratio <= 0 ? 1 : ratio,
    direction,
  );
}

/// The pixels of the screen, for painting sharp lines and areas. A [RetroDesktopPixelPainter] gets one.
///
/// The light comes from the top left, or from the top right where the text runs from right to left. Paint edges with
/// [bevel], [grooveDown], [fall] and [lit], which follow it.
class RetroDesktopPixelGrid {
  RetroDesktopPixelGrid._(
    this.canvas,
    Matrix4 m,
    this._dpr, [
    this.direction = TextDirection.ltr,
  ]) {
    final s = m.storage;
    _sx = s[0].abs() < 1e-9 ? 1 : s[0];
    _sy = s[5].abs() < 1e-9 ? 1 : s[5];
    _tx = s[12];
    _ty = s[13];
    final along = _sy * _dpr;
    hair = math.max(1, along.abs().round()) / along.abs();
    final across = _sx * _dpr;
    hairX = math.max(1, across.abs().round()) / across.abs();
    // A box already drawn flipped across (a grow box turned to its corner) turns its own light round.
    _fromRight = (direction == TextDirection.rtl) != (_sx < 0);
    _halfDown = direction == TextDirection.rtl;
  }

  /// For a `Canvas` alone, without a widget.
  factory RetroDesktopPixelGrid.plain(
    Canvas canvas, {
    TextDirection direction = TextDirection.ltr,
  }) => RetroDesktopPixelGrid._(canvas, Matrix4.identity(), 1, direction);

  /// The canvas.
  final Canvas canvas;
  final double _dpr;
  late final double _sx, _sy, _tx, _ty;

  /// Whether it is painted from left to right or from right to left.
  final TextDirection direction;

  /// Whether the light comes from the right on the screen.
  bool get litFromRight => _fromRight;
  late bool _fromRight;

  // Right to left an x halfway between two device pixels' edges snaps to the left one, toward the end, as left to right
  // it snaps to the right one: so a part drawn right to left lands on the grid as the mirror of itself left to right.
  late bool _halfDown;

  /// An offset away from the light, such as for a shadow: [down], and [across] to the end.
  Offset fall(double across, double down) =>
      Offset(_fromRight ? -across : across, down);

  /// Paints [draw] mirrored in [box] where the light comes from the right. In it, paint as if the light came from the
  /// left.
  void lit(Rect box, void Function() draw) {
    if (!_fromRight) return draw();
    canvas.save();
    canvas.translate(box.left + box.right, 0);
    canvas.scale(-1, 1);
    _fromRight = false;
    final halfDown = _halfDown;
    _halfDown = false;
    try {
      draw();
    } finally {
      _fromRight = true;
      _halfDown = halfDown;
      canvas.restore();
    }
  }

  /// The height and the width of a thin line: about 1, in whole pixels of the screen.
  late final double hair, hairX;

  /// The place nearest to [v] across that is between two pixels.
  double x(double v) {
    final d = (_tx + v * _sx) * _dpr;
    final edge = _halfDown ? (d - .5).ceilToDouble() : d.roundToDouble();
    return (edge / _dpr - _tx) / _sx;
  }

  /// The place nearest to [v] down that is between two pixels.
  double y(double v) =>
      (((_ty + v * _sy) * _dpr).roundToDouble() / _dpr - _ty) / _sy;

  /// A height in whole pixels.
  double extent(double logical) =>
      (logical * (_sy * _dpr).abs()).roundToDouble() / (_sy * _dpr).abs();

  /// A rectangle in whole pixels.
  Rect snap(Rect r) =>
      Rect.fromLTRB(x(r.left), y(r.top), x(r.right), y(r.bottom));

  /// Fills a rectangle.
  void fill(Rect r, Color color) {
    if (color.a == 0) return;
    canvas.drawRect(snap(r), Paint()..color = color);
  }

  /// Fills a rectangle whose edges are already on whole pixels.
  void fillExact(double l, double t, double r, double b, Color color) {
    if (color.a == 0) return;
    canvas.drawRect(Rect.fromLTRB(l, t, r, b), Paint()..color = color);
  }

  /// Fills a rectangle from [top] to [bottom], with the colour [at] at [mid].
  void fillDown(Rect r, Color top, Color bottom, {double mid = .5, Color? at}) {
    final s = snap(r);
    canvas.drawRect(
      s,
      Paint()
        ..shader = ui.Gradient.linear(
          s.topCenter,
          s.bottomCenter,
          at == null ? [top, bottom] : [top, at, bottom],
          at == null ? null : [0, mid, 1],
        ),
    );
  }

  /// Paints a frame 1 wide inside [r].
  void frame(Rect r, Color color) {
    final s = snap(r);
    fillExact(s.left, s.top, s.right, s.top + hair, color);
    fillExact(s.left, s.bottom - hair, s.right, s.bottom, color);
    fillExact(s.left, s.top + hair, s.left + hairX, s.bottom - hair, color);
    fillExact(s.right - hairX, s.top + hair, s.right, s.bottom - hair, color);
  }

  /// Paints the light and the dark edges of a raised rectangle. For one that is pressed in, swap the colours.
  void bevel(Rect r, Color light, Color shade) {
    final s = snap(r);
    final (lit, dark) = _fromRight
        ? (s.right - hairX, s.left)
        : (s.left, s.right - hairX);
    fillExact(s.left, s.bottom - hair, s.right, s.bottom, shade);
    fillExact(dark, s.top, dark + hairX, s.bottom, shade);
    fillExact(s.left, s.top, s.right, s.top + hair, light);
    fillExact(lit, s.top, lit + hairX, s.bottom, light);
  }

  /// Paints a line across.
  void ruleAcross(double l, double r, double at, Color color) {
    final top = y(at);
    fillExact(x(l), top, x(r), top + hair, color);
  }

  /// Paints a line down.
  void ruleDown(double t, double b, double at, Color color) {
    final left = x(at);
    fillExact(left, y(t), left + hairX, y(b), color);
  }

  /// Paints an engraved line down, two pixels wide.
  void grooveDown(double t, double b, double at, Color shade, Color light) {
    ruleDown(t, b, at, _fromRight ? light : shade);
    ruleDown(t, b, at + hairX, _fromRight ? shade : light);
  }

  /// Paints diagonal stripes in a small area.
  void diagonal(
    Rect r,
    double period,
    double width,
    Color color, {
    Color? between,
  }) {
    final s = snap(r);
    if (s.isEmpty) return;
    final stepX = 1 / (_sx.abs() * _dpr), stepY = 1 / (_sy.abs() * _dpr);
    final cols = (s.width / stepX).round(), rows = (s.height / stepY).round();
    if (cols * rows > 400000) {
      retroDesktopDiagonal(canvas, s, period, width, color, between: between);
      return;
    }
    if (between != null) canvas.drawRect(s, Paint()..color = between);
    const root = .7071067811865476;
    final path = Path();
    for (var row = 0; row < rows; row++) {
      final down = s.height - (row + .5) * stepY;
      int? from;
      for (var col = 0; col <= cols; col++) {
        final on =
            col < cols &&
            (root * (s.width - (col + .5) * stepX + down)) % period < width;
        if (on) {
          from ??= col;
        } else if (from != null) {
          path.addRect(
            Rect.fromLTRB(
              s.left + from * stepX,
              s.top + row * stepY,
              s.left + col * stepX,
              s.top + (row + 1) * stepY,
            ),
          );
          from = null;
        }
      }
    }
    canvas.drawPath(path, Paint()..color = color);
  }
}

/// Paints a panel that is set in.
void retroDesktopInset(
  RetroDesktopPixelGrid px,
  Size size, {
  required Color fill,
  required Color outerShade,
  required Color outerLight,
  required Color innerDark,
  required Color innerBody,
}) {
  final r = Offset.zero & size;
  px.fill(r, fill);
  px.bevel(r, outerShade, outerLight);
  final s = px.snap(r);
  final inner = Rect.fromLTRB(
    s.left + px.hairX,
    s.top + px.hair,
    s.right - px.hairX,
    s.bottom - px.hair,
  );
  px.bevel(inner, innerDark, innerBody);
}

/// Paints the lines of a title bar.
void retroDesktopPinstripes(
  RetroDesktopPixelGrid px,
  Rect r,
  Color shade,
  Color light,
) {
  final s = px.snap(r);
  var at = s.top;
  var odd = false;
  // Whole lines only: at a fractional scale a box's foot can cut one short.
  while (at + px.hair <= s.bottom + 1e-6) {
    final next = at + px.hair;
    px.fillExact(s.left, at, s.right, next, odd ? light : shade);
    at = next;
    odd = !odd;
  }
}

/// Paints diagonal stripes in [r].
void retroDesktopDiagonal(
  Canvas canvas,
  Rect r,
  double period,
  double width,
  Color color, {
  Color? between,
  bool down = false,
}) {
  canvas.save();
  canvas.clipRect(r);
  if (between != null) canvas.drawRect(r, Paint()..color = between);
  final step = period * math.sqrt2;
  final across = width * math.sqrt2;
  final span = r.height + r.width;
  final p = Path();
  // Phase runs from the box's corner, as the gradient line does.
  var x = r.left - r.height - step;
  while (x < r.left + span) {
    if (down) {
      p
        ..moveTo(x, r.top)
        ..lineTo(x + across, r.top)
        ..lineTo(x + across + r.height, r.bottom)
        ..lineTo(x + r.height, r.bottom)
        ..close();
    } else {
      p
        ..moveTo(x, r.bottom)
        ..lineTo(x + across, r.bottom)
        ..lineTo(x + across + r.height, r.top)
        ..lineTo(x + r.height, r.top)
        ..close();
    }
    x += step;
  }
  canvas.drawPath(p, Paint()..color = color);
  canvas.restore();
}

/// Paints the desktop with its pattern.
class RetroDesktopDeskPainter extends CustomPainter {
  /// A desktop in [colors].
  RetroDesktopDeskPainter(this.colors);

  /// Its colours.
  final RetroDesktopColors colors;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    canvas.drawRect(r, Paint()..color = colors.desktop);
    retroDesktopDiagonal(
      canvas,
      r,
      12,
      1,
      colors.desktopThreadDark.withValues(
        alpha: colors.desktopThreadDark.a * .12,
      ),
      down: true,
    );
    retroDesktopDiagonal(
      canvas,
      r,
      12,
      1,
      colors.desktopThreadLight.withValues(
        alpha: colors.desktopThreadLight.a * .16,
      ),
    );
    // No glow: the desk is one flat ground and its weave (the material law).
  }

  @override
  bool shouldRepaint(RetroDesktopDeskPainter o) => o.colors != colors;
}

/// Paints a triangle.
void retroDesktopPaintTriangle(
  Canvas canvas,
  Size s,
  AxisDirection dir,
  Color fill,
  Color line,
) {
  // Each direction's triangle on a 12-unit grid.
  const shapes = {
    AxisDirection.down: [Offset(1.5, 3.5), Offset(10.5, 3.5), Offset(6, 9.5)],
    AxisDirection.right: [Offset(3.5, 1.5), Offset(9.5, 6), Offset(3.5, 10.5)],
    AxisDirection.up: [Offset(1.5, 8.5), Offset(10.5, 8.5), Offset(6, 2.5)],
    AxisDirection.left: [Offset(8.5, 1.5), Offset(2.5, 6), Offset(8.5, 10.5)],
  };
  final k = math.min(s.width, s.height) / 12;
  final dx = (s.width - 12 * k) / 2, dy = (s.height - 12 * k) / 2;
  final p = Path()
    ..addPolygon([
      for (final o in shapes[dir]!) Offset(dx + o.dx * k, dy + o.dy * k),
    ], true);
  canvas.drawPath(p, Paint()..color = fill);
  canvas.drawPath(
    p,
    Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = k
      ..strokeJoin = StrokeJoin.round,
  );
}

/// Paints a drawing made of large pixels, without gaps between them.
class RetroDesktopCells {
  /// A drawing whose pixels are [cell] wide.
  RetroDesktopCells(this.px, this.cell, this.width, this.height);

  /// The pixels of the screen.
  final RetroDesktopPixelGrid px;

  /// The width and height of a pixel of the drawing.
  final double cell;

  /// The width that can be painted on.
  final double width;

  /// The height that can be painted on.
  final double height;

  /// Fills [cells], each given by its column and its row.
  void fill(Iterable<(int, int)> cells, Color color) {
    final rows = <int, List<int>>{};
    for (final (x, y) in cells) {
      if (x < 0 || y < 0) continue;
      (rows[y] ??= []).add(x);
    }
    for (final MapEntry(key: y, value: xs) in rows.entries) {
      xs.sort();
      var start = xs.first, prev = start;
      void flush() {
        final top = y * cell, left = start * cell;
        final right = math.min((prev + 1) * cell, width);
        final bottom = math.min(top + cell, height);
        if (right > left && bottom > top) {
          px.fill(Rect.fromLTRB(left, top, right, bottom), color);
        }
      }

      for (final x in xs.skip(1)) {
        if (x == prev || x == prev + 1) {
          prev = x;
          continue;
        }
        flush();
        start = prev = x;
      }
      flush();
    }
  }
}
