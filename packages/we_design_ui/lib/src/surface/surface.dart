import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/theme.dart';
import 'face.dart';

/// One piece of WeUI: a flat box behind [child]. It passes from one [face] to
/// the next at once, as WeUI's parts do, or in [duration].
///
/// Every part stands on one or more.
///
/// ```dart
/// WeSurface(
///   face: WeFace(fill: WeTheme.of(context).colors.card),
///   child: const Padding(padding: EdgeInsets.all(16), child: Text('Films')),
/// )
/// ```
///
/// {@category Surfaces}
class WeSurface extends StatefulWidget {
  /// A piece with [face].
  const WeSurface({
    super.key,
    required this.face,
    this.duration = Duration.zero,
    this.opacity,
    this.overhang = EdgeInsets.zero,
    this.child,
  });

  /// How it looks.
  final WeFace face;

  /// How long a change takes.
  final Duration duration;

  /// The opacity of the box, as a route opens; the child's is its own.
  final Animation<double>? opacity;

  /// How far the box is drawn past [child], off the screen: a sheet's edge
  /// without its corners.
  final EdgeInsets overhang;

  /// What stands on it.
  final Widget? child;

  @override
  State<WeSurface> createState() => _WeSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<WeFace>('face', face));
  }
}

class _WeSurfaceState extends State<WeSurface>
    with SingleTickerProviderStateMixin {
  // Made when a face first changes slowly: most pieces never do.
  AnimationController? _clock;
  late WeFace _from = widget.face;
  late WeFace _to = widget.face;
  WeColors? _colors;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // From light to dark the page turns at once, and the words with it.
    final colors = WeTheme.of(context).colors;
    if (_colors != null && _colors != colors) {
      _from = _to;
      _clock?.value = 1;
    }
    _colors = colors;
  }

  @override
  void didUpdateWidget(WeSurface old) {
    super.didUpdateWidget(old);
    if (widget.face == _to) return;
    if (widget.duration == Duration.zero ||
        RawMotionScope.of(context) == RawMotionMode.off) {
      _from = _to = widget.face;
      _clock?.value = 1;
      return;
    }
    _from = WeFace.lerp(_from, _to, _clock?.value ?? 1);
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
    ink: WeTheme.of(context).colors.ink,
    opacity: widget.opacity,
    overhang: widget.overhang,
    child: widget.child,
  );
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.from,
    required this.to,
    required this.clock,
    required this.ink,
    required this.opacity,
    required this.overhang,
    super.child,
  });

  final WeFace from, to;
  final Animation<double>? clock, opacity;
  final Color ink;
  final EdgeInsets overhang;

  @override
  RenderWeSurface createRenderObject(BuildContext context) =>
      RenderWeSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderWeSurface box) =>
      box._set(this);
}

/// Paints a [WeSurface].
///
/// {@category Surfaces}
class RenderWeSurface extends RenderProxyBox {
  RenderWeSurface._(this._piece);

  _Piece _piece;

  void _set(_Piece piece) {
    final was = _piece;
    if (attached) {
      if (was.clock != piece.clock) {
        was.clock?.removeListener(markNeedsPaint);
        piece.clock?.addListener(markNeedsPaint);
      }
      if (was.opacity != piece.opacity) {
        was.opacity?.removeListener(markNeedsPaint);
        piece.opacity?.addListener(markNeedsPaint);
      }
    }
    _piece = piece;
    if (was.from != piece.from ||
        was.to != piece.to ||
        was.clock != piece.clock ||
        was.opacity != piece.opacity ||
        was.ink != piece.ink ||
        was.overhang != piece.overhang) {
      markNeedsPaint();
    }
  }

  /// The face as it is drawn now.
  WeFace get face =>
      WeFace.lerp(_piece.from, _piece.to, _piece.clock?.value ?? 1);

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _piece.clock?.addListener(markNeedsPaint);
    _piece.opacity?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _piece.clock?.removeListener(markNeedsPaint);
    _piece.opacity?.removeListener(markNeedsPaint);
    super.detach();
  }

  Rect get _drawn {
    final past = _piece.overhang;
    return -past.topLeft & past.inflateSize(size);
  }

  // How wide the line of focus is.
  static const double _ring = 2;

  // WeUI's shadow: 8 down, 25 wide, a tenth of black.
  static const double _fall = 8, _soft = 12.5, _dark = 0.1;

  @override
  Rect get paintBounds {
    final f = face;
    final ring = f.focus ? math.max(0.0, _ring + f.focusGap) : 0.0;
    final own = f.shadows;
    final out = own != null
        ? math.max(ring, _reach(own))
        : f.lift > 0
        ? math.max(ring, _fall + _soft * math.max(1, f.lift) * 2.5)
        : ring;
    return out > 0 ? _drawn.inflate(out) : _drawn;
  }

  // The soft shadow, in rings that grow fainter outward. A blur would look the
  // same, but the web gives the graphics card six programs for its first one,
  // and the page stands still for half a second meanwhile.
  static void _shadow(Canvas canvas, RRect box, double lift, double most) {
    final soft = _soft * math.max(1, lift);
    final step = soft / 6;
    final from = box.shift(const Offset(0, _fall));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = step;
    // From under the box, which hides what is further in.
    for (var out = -_fall - step; out < soft * 2.4; out += step) {
      final share = 1 / (1 + math.exp(1.7 * (out + step / 2) / soft));
      canvas.drawRRect(
        from.inflate(out + step / 2),
        paint..color = Color.fromRGBO(0, 0, 0, most * share),
      );
    }
  }

  // A line inside a row is at every corner as round as a block's, one in from
  // its edge: words under a field end the block at any row.
  static RRect _inside(RRect box) {
    Radius round(Radius own) => Radius.circular(math.max(own.x, 7));
    return RRect.fromRectAndCorners(
      box.outerRect,
      topLeft: round(box.tlRadius),
      topRight: round(box.trRadius),
      bottomLeft: round(box.blRadius),
      bottomRight: round(box.brRadius),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final f = face;
    final shown = (_piece.opacity?.value ?? 1).clamp(0.0, 1.0);
    Color faded(Color color) =>
        shown == 1 ? color : color.withValues(alpha: color.a * shown);
    final draws = !size.isEmpty && shown > 0;
    final box = f.boxIn(_drawn.shift(offset));
    if (draws) {
      final canvas = context.canvas;
      if (f.shadows case final own?) {
        wePaintShadows(canvas, box, own, shown, isClear: f.fill.a < 1);
      } else if (f.lift > 0) {
        _shadow(canvas, box, f.lift, _dark * math.min(1, f.lift) * shown);
      }
      if (f.fill.a > 0) {
        canvas.drawRRect(box, Paint()..color = faded(f.fill));
      }
      final line = f.line;
      if (f.rim == null && line != null && line.a > 0 && f.lineWidth > 0) {
        canvas.drawRRect(
          box.deflate(f.lineWidth / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = f.lineWidth
            ..color = faded(line),
        );
      }
      final under = f.underline;
      if (under != null && under.a > 0) {
        final all = f.underlineInset.deflateRect(box.outerRect);
        canvas.drawRect(
          Rect.fromLTRB(
            all.left,
            all.bottom - f.lineWidth,
            all.right,
            all.bottom,
          ),
          Paint()..color = faded(under),
        );
      }
    }
    super.paint(context, offset);
    if (!draws) return;
    if (f.rim case final rim? when rim.style != BorderStyle.none) {
      context.canvas.drawRRect(
        box.deflate(rim.width / 2),
        rim.toPaint()..color = faded(rim.color),
      );
    }
    if (f.veil case final veil? when veil.a > 0) {
      context.canvas.drawRRect(box, Paint()..color = faded(veil));
    }
    if (f.focus) {
      final out = f.focusGap + _ring / 2;
      context.canvas.drawRRect(
        out >= 0
            ? RawCornerBorder.outsetRRect(box, out)
            : _inside(box.deflate(-out)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _ring
          ..color = faded(_piece.ink.withValues(alpha: 1)),
      );
    }
  }
}

// How far the shadows a style gives reach.
double _reach(List<BoxShadow>? shadows) => [
  for (final shadow in shadows ?? const <BoxShadow>[])
    shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
].fold(0, math.max);

/// Paints the [shadows] a style gives a [box]; round one that lets its ground
/// through, [isClear], they show round it alone. Not exported.
void wePaintShadows(
  Canvas canvas,
  RRect box,
  List<BoxShadow> shadows,
  double shown, {
  required bool isClear,
}) {
  if (isClear) {
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(box.outerRect.inflate(_reach(shadows) + 1))
          ..addRRect(box),
      );
  }
  for (final shadow in shadows) {
    final color = shadow.color;
    canvas.drawRRect(switch (shadow.spreadRadius) {
      >= 0 && final out => RawCornerBorder.outsetRRect(
        box.shift(shadow.offset),
        out,
      ),
      final further => box.shift(shadow.offset).inflate(further),
    }, shadow.toPaint()..color = color.withValues(alpha: color.a * shown));
  }
  if (isClear) canvas.restore();
}
