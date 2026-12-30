import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/theme.dart';
import 'face.dart';

/// The curve of a colour that changes, and of something that slides or unfolds:
/// slow at both ends.
const Curve antEaseInOut = Cubic(0.645, 0.045, 0.355, 1);

/// The curve of something that appears: slow at the end.
const Curve antEaseOut = Cubic(0.215, 0.61, 0.355, 1);

/// A curve that is fast at first and then slow for long.
const Curve antEaseOutCirc = Cubic(0.08, 0.82, 0.17, 1);

/// The curve of something that disappears: slow at the start.
const Curve antEaseInOutCirc = Cubic(0.78, 0.14, 0.15, 0.86);

/// The curve of a list that opens.
const Curve antEaseOutQuint = Cubic(0.23, 1, 0.32, 1);

/// The curve of a list that closes.
const Curve antEaseInQuint = Cubic(0.755, 0.05, 0.855, 0.06);

/// The curve of a mark that appears: a little past its size and back.
const Curve antEaseOutBack = Cubic(0.12, 0.4, 0.29, 1.46);

/// 100 ms, for a check mark or a tooltip.
const Duration antFast = Duration(milliseconds: 100);

/// 200 ms, for a change of state.
const Duration antMid = Duration(milliseconds: 200);

/// 300 ms, for something large, such as a panel.
const Duration antSlow = Duration(milliseconds: 300);

/// A rounded box behind [child], for a component of your own. When its [face]
/// changes, it fades to the new one in [duration]; on a phone it changes at
/// once.
///
/// ```dart
/// AntSurface(
///   face: AntFace(
///     fill: AntTheme.of(context).colors.container,
///     radius: 8,
///   ),
///   child: const Padding(padding: EdgeInsets.all(24), child: Text('Films')),
/// )
/// ```
///
/// {@category Surfaces}
class AntSurface extends StatefulWidget {
  /// A box with [face].
  const AntSurface({
    super.key,
    required this.face,
    this.duration = antMid,
    this.curve = Curves.ease,
    this.child,
  });

  /// The background, the border, the corners and the shadow.
  final AntFace face;

  /// How long a change takes.
  final Duration duration;

  /// The curve of a change.
  final Curve curve;

  /// The content.
  final Widget? child;

  @override
  State<AntSurface> createState() => _AntSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<AntFace>('face', face));
  }
}

class _AntSurfaceState extends State<AntSurface>
    with SingleTickerProviderStateMixin {
  // Made when a face first changes: most pieces never do.
  AnimationController? _clock;
  late AntFace _from = widget.face;
  late AntFace _to = widget.face;
  AntColors? _colors;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // From light to dark the page turns at once, and the words with it.
    final colors = AntTheme.of(context).colors;
    if (_colors != null && _colors != colors) {
      _from = _to;
      _clock?.value = 1;
    }
    _colors = colors;
  }

  @override
  void didUpdateWidget(AntSurface old) {
    super.didUpdateWidget(old);
    if (widget.face == _to) return;
    if (widget.duration == Duration.zero ||
        AntTheme.of(context).isMobile ||
        RawMotionScope.of(context) == RawMotionMode.off) {
      _from = _to = widget.face;
      _clock?.value = 1;
      return;
    }
    _from = AntFace.lerp(
      _from,
      _to,
      widget.curve.transform(_clock?.value ?? 1),
    );
    _to = widget.face;
    (_clock ??= AnimationController(vsync: this))
      ..duration = widget.duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Piece(
    from: _from,
    to: _to,
    clock: _clock,
    curve: widget.curve,
    ring: AntTheme.of(context).colors.primary.border,
    child: widget.child,
  );
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.from,
    required this.to,
    required this.clock,
    required this.curve,
    required this.ring,
    super.child,
  });

  final AntFace from, to;
  final Animation<double>? clock;
  final Curve curve;
  final Color ring;

  @override
  RenderAntSurface createRenderObject(BuildContext context) =>
      RenderAntSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderAntSurface box) =>
      box._set(this);
}

/// The render object of an [AntSurface].
///
/// {@category Surfaces}
class RenderAntSurface extends RenderProxyBox {
  RenderAntSurface._(this._piece);

  _Piece _piece;

  void _set(_Piece piece) {
    final was = _piece;
    if (attached && was.clock != piece.clock) {
      was.clock?.removeListener(markNeedsPaint);
      piece.clock?.addListener(markNeedsPaint);
    }
    _piece = piece;
    if (was.from != piece.from ||
        was.to != piece.to ||
        was.clock != piece.clock ||
        was.ring != piece.ring) {
      markNeedsPaint();
    }
  }

  /// How it is drawn now, also during a change.
  AntFace get face => AntFace.lerp(
    _piece.from,
    _piece.to,
    _piece.curve.transform(_piece.clock?.value ?? 1),
  );

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _piece.clock?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _piece.clock?.removeListener(markNeedsPaint);
    super.detach();
  }

  // How wide the ring of focus is, and the band round a field.
  static const double _ring = 3, _band = 2;

  @override
  Rect get paintBounds {
    final box = Offset.zero & size;
    final f = face;
    var all = box;
    if (f.focus) all = all.inflate(math.max(0, _ring + f.focusGap));
    if (f.glow != null) all = all.expandToInclude(box.inflate(_band));
    for (final shadow in f.shadows) {
      all = all.expandToInclude(
        box
            .shift(shadow.offset)
            .inflate(math.max(0, shadow.spreadRadius + shadow.blurSigma * 3)),
      );
    }
    return all;
  }

  // A ring inside a row is round at every corner, also where the row is not.
  static RRect _inside(RRect box, double least) {
    Radius round(Radius own) => Radius.circular(math.max(own.x, least));
    return RRect.fromRectAndCorners(
      box.outerRect,
      topLeft: round(box.tlRadius),
      topRight: round(box.trRadius),
      bottomLeft: round(box.blRadius),
      bottomRight: round(box.brRadius),
    );
  }

  // Dashes of three widths with gaps of two, as a browser draws them.
  static void _dash(Canvas canvas, RRect edge, Paint paint, double width) {
    final dash = width * 3;
    for (final line in (Path()..addRRect(edge)).computeMetrics()) {
      final count = math.max(1, (line.length / (dash * 5 / 3)).round());
      final step = line.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(
          line.extractPath(i * step, i * step + step * 0.6),
          paint,
        );
      }
    }
  }

  static void _drawLine(Canvas canvas, AntFace f, RRect box) {
    final line = f.line;
    if (line == null || line.a <= 0 || f.lineWidth <= 0) return;
    final edge = box.deflate(f.lineWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = f.lineWidth
      ..color = line;
    f.dashed
        ? _dash(canvas, edge, paint, f.lineWidth)
        : canvas.drawRRect(edge, paint);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final f = face;
    final canvas = context.canvas;
    final box = f.boxIn(offset & size);
    if (!size.isEmpty) {
      // Under a clear face they would show through.
      final cut = f.fill.a < 1 && f.shadows.any((shadow) => shadow.color.a > 0);
      if (cut) {
        canvas
          ..save()
          ..clipPath(
            Path()
              ..fillType = PathFillType.evenOdd
              ..addRect(paintBounds.shift(offset).inflate(1))
              ..addRRect(box),
          );
      }
      for (final shadow in f.shadows) {
        if (shadow.color.a <= 0) continue;
        canvas.drawRRect(
          RawCornerBorder.outsetRRect(
            box.shift(shadow.offset),
            shadow.spreadRadius,
          ),
          shadow.toPaint(),
        );
      }
      if (cut) canvas.restore();
      if (f.glow case final glow? when glow.a > 0) {
        canvas.drawDRRect(
          RawCornerBorder.outsetRRect(box, _band),
          box,
          Paint()..color = glow,
        );
      }
      if (f.fill.a > 0) canvas.drawRRect(box, Paint()..color = f.fill);
      if (!f.isRimmed) _drawLine(canvas, f, box);
    }
    super.paint(context, offset);
    if (size.isEmpty) return;
    if (f.isRimmed) _drawLine(context.canvas, f, box);
    if (f.veil case final veil?) {
      context.canvas.drawRRect(box, Paint()..color = veil);
    }
    if (f.focus) {
      final out = f.focusGap + _ring / 2;
      context.canvas.drawRRect(
        out >= 0
            ? RawCornerBorder.outsetRRect(box, out)
            : _inside(box.deflate(-out), 4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _ring
          ..color = _piece.ring,
      );
    }
  }
}
