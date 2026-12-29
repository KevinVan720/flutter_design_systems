import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/shape.dart';
import '../theme/static_color.dart';
import '../theme/theme.dart';
import 'face.dart';

/// How Spectrum's states change: 150 ms, slow at both ends.
const Curve spectrumEase = Cubic(0.45, 0, 0.4, 1);

/// How a piece comes to rest.
const Curve spectrumEaseOut = Cubic(0, 0, 0.4, 1);

/// How a piece leaves.
const Curve spectrumEaseIn = Cubic(0.5, 0, 1, 1);

/// One piece of Spectrum: a flat rounded box behind [child], which passes from
/// one [face] to the next in 150 ms.
///
/// Every part stands on one or more.
///
/// ```dart
/// SpectrumSurface(
///   face: SpectrumFace(
///     fill: SpectrumTheme.of(context).colors.layer1,
///     radius: 10,
///   ),
///   child: const Padding(padding: EdgeInsets.all(16), child: Text('Files')),
/// )
/// ```
///
/// {@category Surfaces}
class SpectrumSurface extends StatefulWidget {
  /// A piece with [face].
  const SpectrumSurface({
    super.key,
    required this.face,
    this.fades = true,
    this.overhang = EdgeInsets.zero,
    this.child,
  });

  /// How it looks.
  final SpectrumFace face;

  /// Whether it passes from one face to the next; a row changes at once, so
  /// that it keeps up with a pointer going down a list.
  final bool fades;

  /// How far the box is drawn past [child], off the screen: a sheet's edge
  /// without its corners.
  final EdgeInsets overhang;

  /// What stands on it.
  final Widget? child;

  @override
  State<SpectrumSurface> createState() => _SpectrumSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SpectrumFace>('face', face));
  }
}

/// The colour of the ring of keyboard focus round the pieces in [child], in
/// place of the theme's: on a ground of a colour of its own the ring of a part
/// is white or black, as the part is. Not exported.
class SpectrumRing extends InheritedWidget {
  /// Gives [child] a ring of [color].
  const SpectrumRing({super.key, required this.color, required super.child});

  /// [child] with a ring of [own] where that is given.
  static Widget of(SpectrumStaticColor? own, Widget child) =>
      own == null ? child : SpectrumRing(color: own[1000], child: child);

  /// The ring's colour.
  final Color color;

  static Color? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumRing>()?.color;

  @override
  bool updateShouldNotify(SpectrumRing old) => old.color != color;
}

class _SpectrumSurfaceState extends State<SpectrumSurface>
    with SingleTickerProviderStateMixin {
  // Made when a face first changes: most pieces never do.
  AnimationController? _clock;
  late SpectrumFace _from = widget.face;
  late SpectrumFace _to = widget.face;
  late List<_Shadow> _shadowsFrom = _shadowsOf(widget.face);
  SpectrumColors? _colors;

  double get _t => spectrumEase.transform(_clock?.value ?? 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // From light to dark the page turns at once, and the words with it.
    final colors = SpectrumTheme.of(context).colors;
    if (_colors != null && _colors != colors) {
      _from = _to;
      _shadowsFrom = _shadowsOf(_to);
      _clock?.value = 1;
    }
    _colors = colors;
  }

  @override
  void didUpdateWidget(SpectrumSurface old) {
    super.didUpdateWidget(old);
    if (widget.face == _to) return;
    if (!widget.fades || RawMotionScope.of(context) == RawMotionMode.off) {
      _from = _to = widget.face;
      _shadowsFrom = _shadowsOf(_to);
      _clock?.value = 1;
      return;
    }
    _shadowsFrom = _lerpShadows(_shadowsFrom, _shadowsOf(_to), _t);
    _from = SpectrumFace.lerp(_from, _to, _t);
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
  Widget build(BuildContext context) => _Piece(
    from: _from,
    to: _to,
    shadowsFrom: _shadowsFrom,
    clock: _clock,
    colors: SpectrumTheme.of(context).colors,
    ring: SpectrumRing._of(context),
    overhang: widget.overhang,
    direction: Directionality.of(context),
    child: widget.child,
  );
}

// One layer of shadow: how far down, how soft, how strong. Softer than 0.5: a
// phone's renderer takes less for no blur, and blurs it the long way.
typedef _Shadow = (double y, double sigma, double alpha);

List<_Shadow> _shadowsOf(SpectrumFace face) =>
    switch (face.shadows == null ? face.elevation : SpectrumElevation.none) {
      SpectrumElevation.none => const [(2, 4, 0), (1, 2, 0), (0, 0.51, 0)],
      SpectrumElevation.emphasized => const [
        (2, 4, 0.08),
        (1, 2, 0.04),
        (0, 0.51, 0.08),
      ],
      SpectrumElevation.elevated => const [
        (4, 6, 0.08),
        (2, 3, 0.04),
        (0, 1, 0.12),
      ],
      SpectrumElevation.dragged => const [
        (12, 8, 0.08),
        (6, 4, 0.04),
        (0, 3, 0.16),
      ],
    };

bool _isSeen(_Shadow shadow) => shadow.$3 > 0;

List<_Shadow> _lerpShadows(List<_Shadow> a, List<_Shadow> b, double t) {
  if (t >= 1) return b;
  if (t <= 0) return a;
  double l(double x, double y) => x + (y - x) * t;
  return [
    for (var i = 0; i < a.length; i++)
      (l(a[i].$1, b[i].$1), l(a[i].$2, b[i].$2), l(a[i].$3, b[i].$3)),
  ];
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.from,
    required this.to,
    required this.shadowsFrom,
    required this.clock,
    required this.colors,
    required this.ring,
    required this.overhang,
    required this.direction,
    super.child,
  });

  final SpectrumFace from, to;
  final List<_Shadow> shadowsFrom;
  final Animation<double>? clock;
  final SpectrumColors colors;
  final Color? ring;
  final EdgeInsets overhang;
  final TextDirection direction;

  @override
  RenderSpectrumSurface createRenderObject(BuildContext context) =>
      RenderSpectrumSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderSpectrumSurface box) =>
      box._set(this);
}

/// Paints a [SpectrumSurface].
///
/// {@category Surfaces}
class RenderSpectrumSurface extends RenderProxyBox {
  RenderSpectrumSurface._(this._piece);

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
        was.colors != piece.colors ||
        was.ring != piece.ring ||
        was.direction != piece.direction ||
        was.overhang != piece.overhang) {
      markNeedsPaint();
    }
  }

  double get _t => spectrumEase.transform(_piece.clock?.value ?? 1);

  /// The face as it is drawn now.
  SpectrumFace get face => SpectrumFace.lerp(_piece.from, _piece.to, _t);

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

  Rect get _drawn {
    final past = _piece.overhang;
    return -past.topLeft & past.inflateSize(size);
  }

  // How wide the ring of focus is.
  static const double _ring = 2;

  List<_Shadow> get _shadows =>
      _lerpShadows(_piece.shadowsFrom, _shadowsOf(_piece.to), _t);

  @override
  Rect get paintBounds {
    final to = _piece.to;
    var out = to.focus ? math.max(0.0, _ring + to.focusGap) : 0.0;
    if (to.lineOutside) out = math.max(out, to.lineWidth);
    for (final (y, sigma, alpha) in _shadows) {
      if (alpha > 0) out = math.max(out, y + sigma * 3);
    }
    var all = out > 0 ? _drawn.inflate(out) : _drawn;
    for (final shadow in to.shadows ?? const <BoxShadow>[]) {
      all = all.expandToInclude(
        _drawn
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

  static void _drawLine(Canvas canvas, SpectrumFace f, RRect box) {
    final line = f.line;
    if (line == null || line.a <= 0 || f.lineWidth <= 0) return;
    canvas.drawRRect(
      f.lineOutside
          ? RawCornerBorder.outsetRRect(box, f.lineWidth / 2)
          : box.deflate(f.lineWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = f.lineWidth
        ..color = line,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final f = face;
    final canvas = context.canvas;
    if (!size.isEmpty) {
      final box = f.boxIn(_drawn.shift(offset));
      final strength = _piece.colors.isDark ? 3 : 1;
      final own = f.shadows ?? const <BoxShadow>[];
      // Under a clear face they would show through.
      final cut = f.fill.a < 1 && (own.isNotEmpty || _shadows.any(_isSeen));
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
      for (final (y, sigma, alpha) in _shadows) {
        if (alpha <= 0) continue;
        canvas.drawRRect(
          box.shift(Offset(0, y)),
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, alpha * strength)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
        );
      }
      for (final shadow in own) {
        canvas.drawRRect(
          RawCornerBorder.outsetRRect(
            box.shift(shadow.offset),
            shadow.spreadRadius,
          ),
          shadow.toPaint(),
        );
      }
      if (cut) canvas.restore();
      if (f.fill.a > 0) canvas.drawRRect(box, Paint()..color = f.fill);
      final gradient = f.gradient;
      if (gradient != null) {
        canvas.drawRRect(
          box,
          Paint()
            ..shader = gradient.createShader(
              box.outerRect,
              textDirection: _piece.direction,
            ),
        );
      }
      if (!f.isRimmed) _drawLine(canvas, f, box);
    }
    super.paint(context, offset);
    if (f.isRimmed && !size.isEmpty) {
      _drawLine(context.canvas, f, f.boxIn(_drawn.shift(offset)));
    }
    if (f.focus && !size.isEmpty) {
      final box = f.boxIn(_drawn.shift(offset));
      final out = f.focusGap + _ring / 2;
      context.canvas.drawRRect(
        out >= 0
            ? RawCornerBorder.outsetRRect(box, out)
            : _inside(box.deflate(-out), 7),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _ring
          ..color = _piece.ring ?? _piece.colors.focus,
      );
    }
  }
}
