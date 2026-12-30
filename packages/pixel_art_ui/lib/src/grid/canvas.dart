import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'grid.dart';
import 'shape.dart';

/// The order in which dots are added to a pattern of 4 by 4 as it gets denser,
/// from 0 to 15.
///
/// {@category Grid}
const List<List<int>> pixelBayer4 = [
  [0, 8, 2, 10],
  [12, 4, 14, 6],
  [3, 11, 1, 9],
  [15, 7, 13, 5],
];

// Tiles by (level, colour). Cleared, not disposed, when full: a picture that
// still draws an old tile keeps its own reference.
final Map<(int, int), ui.Image> _tiles = {};

/// Deletes the images of dot patterns that Pixel keeps. A test that looks for
/// leaks calls it after each test, with `tearDown(debugPixelDisposeTiles)`; an
/// app doesn't need it.
@visibleForTesting
void debugPixelDisposeTiles() {
  for (final image in _tiles.values) {
    image.dispose();
  }
  _tiles.clear();
}

ui.Image _tile(int level, Color ink) {
  final key = (level, ink.toARGB32());
  final hit = _tiles[key];
  if (hit != null) return hit;
  if (_tiles.length > 256) _tiles.clear();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final paint = Paint()
    ..color = ink
    ..isAntiAlias = false;
  for (var y = 0; y < 4; y++) {
    for (var x = 0; x < 4; x++) {
      if (pixelBayer4[y][x] < level) {
        canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), paint);
      }
    }
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(4, 4);
  picture.dispose();
  return _tiles[key] = image;
}

/// A picture in one colour, given as rows of text: `#` is a pixel, anything
/// else is empty.
///
/// ```dart
/// final arrow = PixelBitmap(const ['#..', '##.', '###', '##.', '#..']);
/// ```
///
/// {@category Grid}
@immutable
class PixelBitmap {
  /// A picture drawn by [rows].
  PixelBitmap(List<String> rows)
    : width = rows.isEmpty ? 0 : rows.first.length,
      height = rows.length,
      runs = _runs(rows);

  /// The width in art pixels.
  final int width;

  /// The height in art pixels.
  final int height;

  /// The pixels as rectangles: x, y, width and height.
  final List<(int, int, int, int)> runs;

  static List<(int, int, int, int)> _runs(List<String> rows) {
    final s = PixelRuns(rows.length);
    for (var y = 0; y < rows.length; y++) {
      final r = rows[y];
      var x = 0;
      while (x < r.length) {
        if (r[x] == '#') {
          final x0 = x;
          while (x < r.length && r[x] == '#') {
            x++;
          }
          s.add(y, x0, x);
        } else {
          x++;
        }
      }
    }
    return s.rects();
  }
}

/// Draws rectangles, shapes, dot patterns and pictures in art pixels, with
/// sharp edges.
///
/// An art pixel is one square of [grid]. Positions are from the top left;
/// [startRect] counts from the start side instead.
///
/// {@category Grid}
class PixelCanvas {
  /// Draws on [canvas] from [origin], in an area [width] by [height] art pixels
  /// large.
  PixelCanvas(
    this.canvas,
    this.origin,
    this.grid, {
    required this.width,
    required this.height,
    this.textDirection = TextDirection.ltr,
    this.gridX = 0,
    this.gridY = 0,
  });

  /// The canvas it draws on.
  final Canvas canvas;

  /// The position of art pixel (0, 0). It must be on the grid.
  final Offset origin;

  /// The grid.
  final PixelGrid grid;

  /// The width in art pixels.
  final int width;

  /// The height in art pixels.
  final int height;

  /// The text direction, which says where the start side is.
  final TextDirection textDirection;

  /// The column of [origin] on the grid of the whole window, so that dot
  /// patterns beside each other fit together.
  final int gridX;

  /// The row of [origin] on the grid of the whole window.
  final int gridY;

  /// Whether the start side is on the right.
  bool get rtl => textDirection == TextDirection.rtl;

  final Paint _paint = Paint()..isAntiAlias = false;

  Rect _rect(int x, int y, int w, int h) {
    final u = grid.unit;
    return Rect.fromLTWH(origin.dx + x * u, origin.dy + y * u, w * u, h * u);
  }

  /// Fills [w] by [h] art pixels at [x], [y] with [color].
  void rect(int x, int y, int w, int h, Color color) {
    if (w <= 0 || h <= 0 || color.a == 0) return;
    _paint
      ..color = color
      ..shader = null;
    canvas.drawRect(_rect(x, y, w, h), _paint);
  }

  /// As [rect], with [x] counted from the start side.
  void startRect(int x, int y, int w, int h, Color color) =>
      rect(rtl ? width - x - w : x, y, w, h, color);

  /// Fills [runs] with [color], moved by [dx] and [dy].
  void runs(PixelRuns runs, Color color, {int dx = 0, int dy = 0}) {
    if (color.a == 0) return;
    for (final (x, y, w, h) in runs.rects()) {
      rect(x + dx, y + dy, w, h, color);
    }
  }

  /// Fills [shape] with [color], moved by [dx] and [dy].
  void shape(PixelShape shape, Color color, {int dx = 0, int dy = 0}) =>
      runs(shape.fill(), color, dx: dx, dy: dy);

  /// Fills a rectangle with a pattern of dots in [ink]. [level] says how many
  /// of 16 pixels are filled.
  void dither(int x, int y, int w, int h, Color ink, int level) {
    if (level <= 0 || w <= 0 || h <= 0 || ink.a == 0) return;
    if (level >= 16) return rect(x, y, w, h, ink);
    _dithered(ink, level, () => canvas.drawRect(_rect(x, y, w, h), _paint));
  }

  // Draws with [_paint] in ordered dither.
  void _dithered(Color ink, int level, VoidCallback draw) {
    final u = grid.unit;
    final ox = origin.dx - (gridX & 3) * u, oy = origin.dy - (gridY & 3) * u;
    final matrix = Matrix4.identity()
      ..translateByDouble(ox, oy, 0, 1)
      ..scaleByDouble(u, u, 1, 1);
    _paint
      ..color = const Color(0xFFFFFFFF)
      ..shader = ui.ImageShader(
        _tile(level, ink),
        TileMode.repeated,
        TileMode.repeated,
        matrix.storage,
        filterQuality: FilterQuality.none,
      );
    draw();
    _paint.shader = null;
  }

  /// As [dither], inside [shape], moved by [dx] and [dy].
  void ditherShape(
    PixelShape shape,
    Color ink,
    int level, {
    int dx = 0,
    int dy = 0,
  }) {
    if (level <= 0 || ink.a == 0) return;
    if (level >= 16) return this.shape(shape, ink, dx: dx, dy: dy);
    // Its rectangles one by one: a clip to them all is a picture to a browser's
    // engine, drawn anew for every place a scroll takes it to.
    _dithered(ink, level, () {
      for (final (x, y, w, h) in shape.fill().rects()) {
        canvas.drawRect(_rect(x + dx, y + dy, w, h), _paint);
      }
    });
  }

  /// Draws [bitmap] at [x], [y] in [color]. Each of its pixels is [scale] art
  /// pixels wide; [mirror] swaps left and right.
  void bitmap(
    PixelBitmap bitmap,
    int x,
    int y,
    Color color, {
    int scale = 1,
    bool mirror = false,
  }) {
    for (final (bx, by, bw, bh) in bitmap.runs) {
      final xx = mirror ? bitmap.width - bx - bw : bx;
      rect(x + xx * scale, y + by * scale, bw * scale, bh * scale, color);
    }
  }
}

/// Draws on a [PixelCanvas].
typedef PixelPainterCallback = void Function(PixelCanvas canvas);

/// Draws in art pixels behind its child ([painter]) or over it
/// ([foregroundPainter]).
///
/// It is [size] art pixels large; when [size] is null, it is as large as its
/// child, rounded up to whole art pixels.
///
/// ```dart
/// PixelPaint(
///   size: (12, 12),
///   painter: (canvas) => canvas.shape(PixelShape.box(12, 12, PixelCorners.small), face),
/// )
/// ```
///
/// {@category Grid}
class PixelPaint extends SingleChildRenderObjectWidget {
  /// Draws [painter] behind [child] and [foregroundPainter] over it.
  const PixelPaint({
    super.key,
    this.painter,
    this.foregroundPainter,
    this.size,
    this.minSize,
    this.repaint,
    super.child,
  });

  /// Draws behind the child.
  final PixelPainterCallback? painter;

  /// Draws over the child.
  final PixelPainterCallback? foregroundPainter;

  /// The width and height in art pixels; null takes the size of the child.
  final (int, int)? size;

  /// The smallest width and height in art pixels, when [size] is null.
  final (int, int)? minSize;

  /// Draws again when this notifies, such as an animation.
  final Listenable? repaint;

  @override
  RenderPixelPaint createRenderObject(BuildContext context) => RenderPixelPaint(
    grid: PixelGrid.of(context),
    textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    painter: painter,
    foregroundPainter: foregroundPainter,
    size: size,
    minSize: minSize,
    repaint: repaint,
  );

  @override
  void updateRenderObject(BuildContext context, RenderPixelPaint renderObject) {
    renderObject
      ..grid = PixelGrid.of(context)
      ..textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr
      ..painter = painter
      ..foregroundPainter = foregroundPainter
      ..artSize = size
      ..minSize = minSize
      ..repaint = repaint;
  }
}

/// The render object of a [PixelPaint].
///
/// {@category Grid}
class RenderPixelPaint extends RenderProxyBox {
  /// Draws [painter] on [grid].
  RenderPixelPaint({
    required PixelGrid grid,
    required TextDirection textDirection,
    PixelPainterCallback? painter,
    this._foregroundPainter,
    (int, int)? size,
    (int, int)? minSize,
    Listenable? repaint,
  }) : _grid = grid, // ignore: prefer_initializing_formals, public names.
       _textDirection = textDirection, // ignore: prefer_initializing_formals
       _painter = painter, // ignore: prefer_initializing_formals
       _artSize = size,
       _minSize = minSize, // ignore: prefer_initializing_formals
       _repaint = repaint; // ignore: prefer_initializing_formals

  /// The grid.
  PixelGrid get grid => _grid;
  PixelGrid _grid;
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  /// The text direction, which says where the start side is.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsPaint();
  }

  /// Draws behind the child.
  PixelPainterCallback? get painter => _painter;
  PixelPainterCallback? _painter;
  set painter(PixelPainterCallback? value) {
    _painter = value;
    markNeedsPaint();
  }

  /// Draws over the child.
  PixelPainterCallback? get foregroundPainter => _foregroundPainter;
  PixelPainterCallback? _foregroundPainter;
  set foregroundPainter(PixelPainterCallback? value) {
    _foregroundPainter = value;
    markNeedsPaint();
  }

  /// The width and height in art pixels; null takes the size of the child.
  (int, int)? get artSize => _artSize;
  (int, int)? _artSize;
  set artSize((int, int)? value) {
    if (value == _artSize) return;
    _artSize = value;
    markNeedsLayout();
  }

  /// The smallest width and height in art pixels, when [artSize] is null.
  (int, int)? get minSize => _minSize;
  (int, int)? _minSize;
  set minSize((int, int)? value) {
    if (value == _minSize) return;
    _minSize = value;
    markNeedsLayout();
  }

  /// Draws again when this notifies, such as an animation.
  Listenable? get repaint => _repaint;
  Listenable? _repaint;
  set repaint(Listenable? value) {
    if (value == _repaint) return;
    if (attached) _repaint?.removeListener(markNeedsPaint);
    _repaint = value;
    if (attached) _repaint?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _repaint?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _repaint?.removeListener(markNeedsPaint);
    super.detach();
  }

  BoxConstraints _inner(BoxConstraints constraints) {
    final least = _minSize;
    if (least == null) return constraints;
    return constraints.enforce(
      BoxConstraints(
        minWidth: math.min(_grid.art(least.$1), constraints.maxWidth),
        minHeight: math.min(_grid.art(least.$2), constraints.maxHeight),
      ),
    );
  }

  Size _sized(BoxConstraints constraints, Size? child) {
    final fixed = _artSize;
    if (fixed != null) {
      return constraints.constrain(
        Size(_grid.art(fixed.$1), _grid.art(fixed.$2)),
      );
    }
    if (child == null) return _inner(constraints).smallest;
    return constraints.constrain(
      Size(_grid.ceilExtent(child.width), _grid.ceilExtent(child.height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final fixed = _artSize;
    if (fixed != null) return _sized(constraints, null);
    final c = child;
    return _sized(constraints, c?.getDryLayout(_inner(constraints)));
  }

  @override
  void performLayout() {
    final fixed = _artSize;
    final c = child;
    if (fixed != null) {
      size = _sized(constraints, null);
      c?.layout(BoxConstraints.tight(size));
      return;
    }
    if (c == null) {
      size = _sized(constraints, null);
      return;
    }
    c.layout(_inner(constraints), parentUsesSize: true);
    size = _sized(constraints, c.size);
  }

  double _up(double value, int? least) {
    final floor = (least ?? 0) * _grid.unit;
    return value.isFinite ? math.max(floor, _grid.ceilExtent(value)) : value;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _artSize != null
      ? _grid.art(_artSize!.$1)
      : _up(super.computeMinIntrinsicWidth(height), _minSize?.$1);

  @override
  double computeMaxIntrinsicWidth(double height) => _artSize != null
      ? _grid.art(_artSize!.$1)
      : _up(super.computeMaxIntrinsicWidth(height), _minSize?.$1);

  @override
  double computeMinIntrinsicHeight(double width) => _artSize != null
      ? _grid.art(_artSize!.$2)
      : _up(super.computeMinIntrinsicHeight(width), _minSize?.$2);

  @override
  double computeMaxIntrinsicHeight(double width) => _artSize != null
      ? _grid.art(_artSize!.$2)
      : _up(super.computeMaxIntrinsicHeight(width), _minSize?.$2);

  @override
  bool hitTestSelf(Offset position) => child == null && _artSize != null;

  PixelCanvas _canvas(PaintingContext context, Offset offset) {
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    final delta = _grid.snap(global);
    final ap = _grid.devicePixels;
    final dpr = _grid.devicePixelRatio;
    return PixelCanvas(
      context.canvas,
      offset + delta,
      _grid,
      width: _grid.round(size.width),
      height: _grid.round(size.height),
      textDirection: _textDirection,
      gridX: (((global.dx * dpr) / ap).round()),
      gridY: (((global.dy * dpr) / ap).round()),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final back = _painter;
    if (back != null) back(_canvas(context, offset));
    final c = child;
    if (c != null) context.paintChild(c, offset);
    final front = _foregroundPainter;
    if (front != null) front(_canvas(context, offset));
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelGrid>('grid', _grid))
      ..add(
        DiagnosticsProperty<(int, int)?>(
          'artSize',
          _artSize,
          defaultValue: null,
        ),
      );
  }
}
