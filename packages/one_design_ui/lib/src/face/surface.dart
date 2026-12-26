import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/motion.dart';
import '../theme/theme.dart';
import 'face.dart';
import 'outline.dart';

/// One piece of One UI: a box of one colour with round corners behind [child].
///
/// Every part stands on one or more. It moves from wherever it is to each new
/// [face], and gets a little darker (in the dark look, lighter) under a pointer
/// and a press.
///
/// ```dart
/// OneSurface(
///   face: OneFace(fill: OneTheme.of(context).colors.card),
///   child: const Padding(padding: EdgeInsets.all(18), child: Text('Today')),
/// )
/// ```
///
/// {@category Surfaces}
class OneSurface extends StatefulWidget {
  /// A piece with [face].
  const OneSurface({
    super.key,
    required this.face,
    this.states = const <WidgetState>{},
    this.feel,
    this.washes = true,
    this.wash,
    this.corners = OneCorners.all,
    this.overhang = EdgeInsets.zero,
    this.opacity,
    this.child,
  });

  /// How it looks in its [states].
  final OneFace face;

  /// Its states: what a pointer, a press and the keyboard do to it.
  final Set<WidgetState> states;

  /// Its levers; the theme's when null.
  final OneFeel? feel;

  /// Whether a pointer and a press darken it.
  final bool washes;

  /// What is laid over it then; the theme's `OneColors.wash` when null.
  final Color? wash;

  /// Which of its corners are round.
  final OneCorners corners;

  /// How far the box is drawn past [child]: a sheet's foot under the screen's.
  final EdgeInsets overhang;

  /// The opacity of the box as a route opens; the child's is its own.
  final Animation<double>? opacity;

  /// What stands on it.
  final Widget? child;

  @override
  State<OneSurface> createState() => _OneSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OneFace>('face', face))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}

// One number on its way to another, on a spring.
class _Value {
  _Value(this.x) : to = x;

  double x;
  double v = 0;
  double to;
  SpringSimulation? _way;
  double _since = 0;

  bool get moves => _way != null;

  void land(double value) {
    x = to = value;
    v = 0;
    _way = null;
  }

  void aim(double value, SpringDescription spring, double now) {
    if (value == to) return;
    to = value;
    _way = rawSpringSimulation(spring, from: x, to: value, velocity: v);
    _since = now;
  }

  void step(double now) {
    final way = _way;
    if (way == null) return;
    final t = now - _since;
    x = way.x(t);
    v = way.dx(t);
    if (way.isDone(t)) land(to);
  }
}

class _Numbers extends ChangeNotifier {
  final _Value mix = _Value(1);
  final _Value wash = _Value(0);
  final _Value opacity = _Value(1);
  final _Value line = _Value(0);
  final _Value edge = _Value(0);
  final _Value radius = _Value(0);
  Color from = const Color(0x00000000);
  Color fill = const Color(0x00000000);

  late final List<_Value> all = [mix, wash, opacity, line, edge, radius];

  Color get color =>
      mix.x == 1 ? fill : Color.lerp(from, fill, mix.x.clamp(0.0, 1.0))!;

  bool get moves => all.any((value) => value.moves);

  void changed() => notifyListeners();
}

class _OneSurfaceState extends State<OneSurface>
    with SingleTickerProviderStateMixin {
  final _Numbers _n = _Numbers();
  late final Ticker _ticker = createTicker(_tick);
  double _now = 0;
  Duration _last = Duration.zero;
  OneColors? _colors;
  late OneFeel _feel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aim();
  }

  @override
  void didUpdateWidget(OneSurface old) {
    super.didUpdateWidget(old);
    _aim();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _n.dispose();
    super.dispose();
  }

  bool get _pressed =>
      widget.states.contains(WidgetState.pressed) &&
      !widget.states.contains(WidgetState.disabled);

  void _aim() {
    final mode = RawMotionScope.of(context);
    final policy = RawMotionPolicy(mode: mode);
    SpringDescription effect(RawMotion motion) => switch (motion) {
      RawSpringMotion(:final dampingRatio, :final stiffness) => policy.effects(
        dampingRatio: dampingRatio,
        stiffness: stiffness,
      ),
      _ => policy.effects(dampingRatio: 1, stiffness: 400),
    };
    _feel = oneFeelOf(context, own: widget.feel);
    final colors = OneTheme.of(context).colors;
    final first = _colors == null;
    final turned = _colors != colors;
    _colors = colors;
    final face = widget.face;
    final states = widget.states;
    final off = states.contains(WidgetState.disabled);
    final washTo = !widget.washes || off
        ? 0.0
        : _pressed
        ? 1.0
        : states.contains(WidgetState.hovered)
        ? 0.45
        : 0.0;
    final wash = washTo * _feel.press!;
    if (first || mode == RawMotionMode.off) {
      _n
        ..fill = face.fill
        ..mix.land(1)
        ..wash.land(wash)
        ..opacity.land(face.opacity)
        ..line.land(face.line)
        ..edge.land(face.edge == null ? 0 : face.edgeWidth)
        ..radius.land(face.radius);
      if (!first) _n.changed();
      return;
    }
    if (face.fill != _n.fill) {
      if (turned) {
        // From light to dark the page turns at once, and its pieces with it.
        _n
          ..fill = face.fill
          ..mix.land(1);
      } else {
        _n
          ..from = _n.color
          ..fill = face.fill
          ..mix.land(0)
          ..mix.aim(1, effect(OneMotion.colour), _now);
      }
    }
    _n
      ..wash.aim(
        wash,
        effect(_pressed ? OneMotion.pressIn : OneMotion.pressOut),
        _now,
      )
      ..opacity.aim(face.opacity, effect(OneMotion.pressIn), _now)
      ..line.aim(face.line, effect(OneMotion.pressIn), _now)
      ..edge.aim(
        face.edge == null ? 0 : face.edgeWidth,
        effect(OneMotion.pressIn),
        _now,
      )
      ..radius.aim(face.radius, effect(OneMotion.pressIn), _now);
    _n.changed();
    _wake();
  }

  void _wake() {
    if (_ticker.isActive || !_n.moves) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    _now += (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    for (final value in _n.all) {
      value.step(_now);
    }
    _n.changed();
    if (!_n.moves) _ticker.stop();
  }

  @override
  Widget build(BuildContext context) => _Piece(
    numbers: _n,
    face: widget.face,
    wash: widget.wash ?? OneTheme.of(context).colors.wash,
    line: OneTheme.of(context).colors.ink,
    isDark: OneTheme.of(context).colors.isDark,
    lift: _feel.lift!,
    corners: widget.corners,
    overhang: widget.overhang,
    opacity: widget.opacity,
    child: widget.child,
  );
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.numbers,
    required this.face,
    required this.wash,
    required this.line,
    required this.isDark,
    required this.lift,
    required this.corners,
    required this.overhang,
    required this.opacity,
    super.child,
  });

  final _Numbers numbers;
  final OneFace face;
  final Color wash, line;
  final bool isDark;
  final double lift;
  final OneCorners corners;
  final EdgeInsets overhang;
  final Animation<double>? opacity;

  @override
  RenderOneSurface createRenderObject(BuildContext context) =>
      RenderOneSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderOneSurface box) =>
      box._set(this);
}

/// Paints a [OneSurface].
///
/// {@category Surfaces}
class RenderOneSurface extends RenderProxyBox {
  RenderOneSurface._(this._piece);

  _Piece _piece;

  void _set(_Piece piece) {
    final old = _piece;
    _piece = piece;
    if (attached) {
      if (old.numbers != piece.numbers) {
        old.numbers.removeListener(markNeedsPaint);
        piece.numbers.addListener(markNeedsPaint);
      }
      if (old.opacity != piece.opacity) {
        old.opacity?.removeListener(markNeedsPaint);
        piece.opacity?.addListener(markNeedsPaint);
      }
    }
    if (old.overhang != piece.overhang) markNeedsLayout();
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _piece.numbers.addListener(markNeedsPaint);
    _piece.opacity?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _piece.numbers.removeListener(markNeedsPaint);
    _piece.opacity?.removeListener(markNeedsPaint);
    super.detach();
  }

  Rect get _box => _piece.overhang.inflateRect(Offset.zero & size);

  @override
  Rect get paintBounds => _box.inflate(switch (_piece.face.lift) {
    OneLift.none => 5,
    OneLift.low => 34,
    OneLift.high => 56,
  });

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) {
      super.paint(context, offset);
      return;
    }
    final n = _piece.numbers;
    final face = _piece.face;
    final canvas = context.canvas;
    final shown =
        n.opacity.x.clamp(0.0, 1.0) *
        (_piece.opacity?.value ?? 1).clamp(0.0, 1.0);
    final outline = OneOutline(
      _box.shift(offset),
      math.max(0, n.radius.x),
      smooth: face.smooth,
      corners: _piece.corners,
    );
    final color = n.color;
    final alpha = color.a * shown;
    if (face.lift != OneLift.none && _piece.lift > 0 && alpha > 0.002) {
      _paintShadow(canvas, outline, shown);
    }
    if (alpha > 0.002) {
      outline.draw(canvas, Paint()..color = color.withValues(alpha: alpha));
    }
    final edge = face.edge;
    if (edge != null && n.edge.x > 0.05) {
      final width = n.edge.x;
      outline
          .deflate(width / 2)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = width
              ..color = edge.withValues(alpha: edge.a * shown),
          );
    }
    super.paint(context, offset);
    // Over what stands on it too: the whole piece gets darker.
    if (n.wash.x > 0.001) {
      final wash = _piece.wash;
      outline.draw(
        context.canvas,
        Paint()
          ..color = wash.withValues(
            alpha: (wash.a * n.wash.x).clamp(0.0, 1.0) * shown,
          ),
      );
    }
    if (n.line.x > 0.01) {
      outline
          .deflate(-face.lineGap - 1)
          .draw(
            context.canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = _piece.line.withValues(
                alpha: _piece.line.a * n.line.x.clamp(0.0, 1.0),
              ),
          );
    }
  }

  void _paintShadow(Canvas canvas, OneOutline outline, double shown) {
    final dark = _piece.isDark;
    final high = _piece.face.lift == OneLift.high;
    final strength = shown * _piece.lift;
    final box = outline.rect;
    Color black(double share) =>
        Color.fromRGBO(0, 0, 0, math.min(share * strength, 1));
    OneOutline moved(double y) => OneOutline(
      box.translate(0, y),
      outline.radius,
      corners: outline.corners,
    );
    // Only round the piece: some of them let the page through.
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(box.inflate(90))
          ..addPath(outline.toPath(), Offset.zero),
      );
    moved(high ? 8 : (dark ? 6 : 5)).draw(
      canvas,
      Paint()
        ..color = black(dark ? 0.4 : (high ? 0.14 : 0.09))
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          high ? 14 : (dark ? 9 : 8),
        ),
    );
    if (!dark) {
      moved(0).draw(
        canvas,
        Paint()
          ..color = black(high ? 0.3 : 0.16)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
      );
    }
    canvas.restore();
    if (dark) {
      outline
          .deflate(0.5)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = Color.fromRGBO(
                255,
                255,
                255,
                math.min(0.055 * strength, 1),
              ),
          );
    }
  }
}
