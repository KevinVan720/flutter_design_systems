import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/theme.dart';
import 'face.dart';

/// One piece of Nothing: a flat rounded box behind [child], which passes from
/// one [face] to the next in 150 ms.
///
/// Every part stands on one or more.
///
/// ```dart
/// NothingSurface(
///   face: NothingFace(fill: NothingTheme.of(context).colors.card),
///   child: const Padding(padding: EdgeInsets.all(16), child: Text('Today')),
/// )
/// ```
///
/// {@category Surfaces}
class NothingSurface extends StatefulWidget {
  /// A piece with [face].
  const NothingSurface({
    super.key,
    required this.face,
    this.opacity,
    this.overhang = EdgeInsets.zero,
    this.child,
  });

  /// How it looks.
  final NothingFace face;

  /// The opacity of the box, as a route opens; the child's is its own.
  final Animation<double>? opacity;

  /// How far the box is drawn past [child], off the screen: a sheet's edge
  /// without its corners.
  final EdgeInsets overhang;

  /// What stands on it.
  final Widget? child;

  @override
  State<NothingSurface> createState() => _NothingSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<NothingFace>('face', face));
  }
}

class _NothingSurfaceState extends State<NothingSurface>
    with SingleTickerProviderStateMixin {
  // Made when a face first changes: most pieces never do.
  AnimationController? _clock;
  late NothingFace _from = widget.face;
  late NothingFace _to = widget.face;
  NothingColors? _colors;

  NothingFace get _now => NothingFace.lerp(_from, _to, _clock?.value ?? 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // From light to dark the page turns at once, and the words with it.
    final colors = NothingTheme.of(context).colors;
    if (_colors != null && _colors != colors) {
      _from = _to;
      _clock?.value = 1;
    }
    _colors = colors;
  }

  @override
  void didUpdateWidget(NothingSurface old) {
    super.didUpdateWidget(old);
    if (widget.face == _to) return;
    if (RawMotionScope.of(context) == RawMotionMode.off) {
      _from = _to = widget.face;
      _clock?.value = 1;
      return;
    }
    _from = _now;
    _to = widget.face;
    (_clock ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    )).forward(from: 0);
  }

  @override
  void dispose() {
    _clock?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NothingThemeData(:colors, :corners) = NothingTheme.of(context);
    return _Piece(
      from: _from,
      to: _to,
      clock: _clock,
      ink: colors.ink,
      page: colors.page,
      ringCorner: math.min(8, corners.group),
      opacity: widget.opacity,
      overhang: widget.overhang,
      child: widget.child,
    );
  }
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.from,
    required this.to,
    required this.clock,
    required this.ink,
    required this.page,
    required this.ringCorner,
    required this.opacity,
    required this.overhang,
    super.child,
  });

  final NothingFace from, to;
  final Animation<double>? clock, opacity;
  final Color ink, page;

  // The least corner of a ring inside it.
  final double ringCorner;
  final EdgeInsets overhang;

  @override
  RenderNothingSurface createRenderObject(BuildContext context) =>
      RenderNothingSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderNothingSurface box) =>
      box._set(this);
}

/// Paints a [NothingSurface].
///
/// {@category Surfaces}
class RenderNothingSurface extends RenderProxyBox {
  RenderNothingSurface._(this._piece);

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
        was.page != piece.page ||
        was.ringCorner != piece.ringCorner ||
        was.overhang != piece.overhang) {
      markNeedsPaint();
    }
  }

  /// The face as it is drawn now.
  NothingFace get face =>
      NothingFace.lerp(_piece.from, _piece.to, _piece.clock?.value ?? 1);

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

  // How wide the ring of focus is.
  static const double _ring = 2;

  @override
  Rect get paintBounds {
    final f = face;
    final ring = f.focus > 0 ? _ring + f.focusGap : 0.0;
    final own = f.shadows;
    final out = math.max(ring, own == null ? f.lift * 2 : _reach(own));
    return out > 0 ? _drawn.inflate(out) : _drawn;
  }

  // How far the shadows a style gives reach.
  static double _reach(List<BoxShadow>? shadows) => [
    for (final shadow in shadows ?? const <BoxShadow>[])
      shadow.offset.distance + shadow.spreadRadius + shadow.blurRadius * 2,
  ].fold(0, math.max);

  // The shadows a style gives. Round a box that lets its ground through they
  // show round it alone.
  static void _own(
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
      canvas.drawRRect(
        RawCornerBorder.outsetRRect(
          box.shift(shadow.offset),
          shadow.spreadRadius,
        ),
        shadow.toPaint()..color = color.withValues(alpha: color.a * shown),
      );
    }
    if (isClear) canvas.restore();
  }

  // A soft shadow, in rings that grow fainter outward. A blur would look the
  // same, but the web gives the graphics card six programs for its first one,
  // and the page stands still for half a second meanwhile.
  static void _shadow(Canvas canvas, RRect box, double lift, double most) {
    final soft = lift / 2, step = soft / 6;
    final from = box.shift(Offset(0, lift / 4));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = step;
    // From under the box, which hides what is further in.
    for (var out = -lift / 4 - step; out < soft * 2.4; out += step) {
      final share = 1 / (1 + math.exp(1.7 * (out + step / 2) / soft));
      canvas.drawRRect(
        from.inflate(out + step / 2),
        paint..color = Color.fromRGBO(0, 0, 0, most * share),
      );
    }
  }

  // On a piece nearer to the ink than to the page the ring inside it has the
  // page's colour, or it can't be seen.
  Color _ringInk(NothingFace f) {
    final fill = f.fill;
    if (f.focusGap >= 0 || fill.a * f.opacity < 0.5) return _piece.ink;
    final light = fill.computeLuminance();
    final toInk = (light - _piece.ink.computeLuminance()).abs();
    final toPage = (light - _piece.page.computeLuminance()).abs();
    return toInk < toPage ? _piece.page : _piece.ink;
  }

  // A ring inside a row is round at every corner, also where the row is not.
  RRect _inside(RRect box) {
    Radius round(Radius own) =>
        Radius.circular(math.max(own.x, _piece.ringCorner));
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
    final canvas = context.canvas;
    final shown = (_piece.opacity?.value ?? 1).clamp(0.0, 1.0);
    final alpha = f.opacity * shown;
    if (!size.isEmpty && alpha > 0) {
      final box = f.boxIn(_drawn.shift(offset));
      final fill = f.fill;
      if (f.shadows case final own?) {
        _own(canvas, box, own, alpha, isClear: fill.a * f.opacity < 1);
      } else if (f.lift > 0) {
        _shadow(canvas, box, f.lift, 0.18 * alpha);
      }
      if (fill.a > 0) {
        canvas.drawRRect(
          box,
          Paint()..color = fill.withValues(alpha: fill.a * alpha),
        );
      }
      final line = f.line;
      if (f.rim == null && line != null && line.a > 0 && f.lineWidth > 0) {
        canvas.drawRRect(
          box.deflate(f.lineWidth / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = f.lineWidth
            ..color = line.withValues(alpha: line.a * alpha),
        );
      }
      final under = f.underline;
      if (under != null && under.a > 0) {
        final all = box.outerRect;
        canvas.drawRect(
          Rect.fromLTRB(all.left, all.bottom - 2, all.right, all.bottom),
          Paint()..color = under.withValues(alpha: under.a * alpha),
        );
      }
    }
    super.paint(context, offset);
    final rim = f.rim;
    if (rim != null &&
        rim.style != BorderStyle.none &&
        !size.isEmpty &&
        alpha > 0) {
      final color = rim.color;
      context.canvas.drawRRect(
        f.boxIn(_drawn.shift(offset)).deflate(rim.width / 2),
        rim.toPaint()..color = color.withValues(alpha: color.a * alpha),
      );
    }
    if (f.focus > 0 && !size.isEmpty) {
      final box = f.boxIn(_drawn.shift(offset));
      final out = f.focusGap + _ring / 2;
      context.canvas.drawRRect(
        out >= 0
            ? RawCornerBorder.outsetRRect(box, out)
            : _inside(box.deflate(-out)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _ring
          ..color = _ringInk(f).withValues(alpha: f.focus * shown),
      );
    }
  }
}
