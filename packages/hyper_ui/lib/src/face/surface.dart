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
import 'touch.dart';

/// One piece of Hyper: a box of one colour with round corners behind [child].
///
/// Every part stands on one or more. It moves from wherever it is to each new
/// [face], gets a little darker (in the dark look, lighter) under a pointer
/// and a press, and gives way under a finger when it has a [sink].
///
/// ```dart
/// HyperSurface(
///   face: HyperFace(fill: HyperTheme.of(context).colors.card),
///   child: const Padding(padding: EdgeInsets.all(16), child: Text('Today')),
/// )
/// ```
///
/// {@category Surfaces}
class HyperSurface extends StatefulWidget {
  /// A piece with [face].
  const HyperSurface({
    super.key,
    required this.face,
    this.states = const <WidgetState>{},
    this.feel,
    this.sink,
    this.tilts = false,
    this.washes = true,
    this.wash,
    this.corners = HyperCorners.all,
    this.overhang = EdgeInsets.zero,
    this.opacity,
    this.child,
  });

  /// How it looks in its [states].
  final HyperFace face;

  /// Its states: what a pointer, a press and the keyboard do to it.
  final Set<WidgetState> states;

  /// Its levers; the theme's when null.
  final HyperFeel? feel;

  /// How small it gets under a finger, 1 being its own size; null for a piece
  /// that keeps it.
  final double? sink;

  /// Whether the side under the finger goes down, as a card's does.
  final bool tilts;

  /// Whether a pointer and a press darken it.
  final bool washes;

  /// What is laid over it then; the theme's `HyperColors.wash` when null.
  final Color? wash;

  /// Which of its corners are round.
  final HyperCorners corners;

  /// How far the box is drawn past [child]: a sheet's foot under the screen's.
  final EdgeInsets overhang;

  /// The opacity of the box as a route opens; the child's is its own.
  final Animation<double>? opacity;

  /// What stands on it.
  final Widget? child;

  @override
  State<HyperSurface> createState() => _HyperSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HyperFace>('face', face))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DoubleProperty('sink', sink, defaultValue: null))
      ..add(FlagProperty('tilts', value: tilts, ifTrue: 'tilts'));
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
  final _Value sink = _Value(1);
  final _Value rx = _Value(0);
  final _Value ry = _Value(0);
  final _Value radius = _Value(0);
  Color from = const Color(0x00000000);
  Color fill = const Color(0x00000000);

  late final List<_Value> all = [
    mix,
    wash,
    opacity,
    line,
    edge,
    sink,
    rx,
    ry,
    radius,
  ];

  Color get color =>
      mix.x == 1 ? fill : Color.lerp(from, fill, mix.x.clamp(0.0, 1.0))!;

  bool get moves => all.any((value) => value.moves);

  void changed() => notifyListeners();
}

class _HyperSurfaceState extends State<HyperSurface>
    with SingleTickerProviderStateMixin {
  final _Numbers _n = _Numbers();
  late final Ticker _ticker = createTicker(_tick);
  double _now = 0;
  Duration _last = Duration.zero;
  HyperPointer? _pointer;
  HyperColors? _colors;
  late HyperFeel _feel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pointer = widget.tilts ? HyperTouch.maybeOf(context) : null;
    if (pointer != _pointer) {
      _pointer?.removeListener(_lean);
      _pointer = pointer?..addListener(_lean);
    }
    _aim();
  }

  @override
  void didUpdateWidget(HyperSurface old) {
    super.didUpdateWidget(old);
    _aim();
  }

  @override
  void dispose() {
    _pointer?.removeListener(_lean);
    _ticker.dispose();
    _n.dispose();
    super.dispose();
  }

  bool get _pressed =>
      widget.states.contains(WidgetState.pressed) &&
      !widget.states.contains(WidgetState.disabled);

  bool _asked = false;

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
    _feel = hyperFeelOf(context, own: widget.feel);
    final colors = HyperTheme.of(context).colors;
    final first = _colors == null;
    final turned = _colors != colors;
    _colors = colors;
    final face = widget.face;
    final states = widget.states;
    final off = states.contains(WidgetState.disabled);
    final washTo = !widget.washes || off
        ? 0.0
        : _pressed
        ? (colors.isDark ? 0.14 : 0.078)
        : states.contains(WidgetState.focused) && face.line > 0
        ? (colors.isDark ? 0.12 : 0.08)
        : states.contains(WidgetState.hovered)
        ? (colors.isDark ? 0.06 : 0.05)
        : 0.0;
    final wash = math.min(washTo * _feel.press!, 1.0);
    if (first || mode == RawMotionMode.off) {
      _n
        ..fill = face.fill
        ..mix.land(1)
        ..wash.land(wash)
        ..opacity.land(face.opacity)
        ..line.land(face.line)
        ..edge.land(face.edge == null ? 0 : face.edgeWidth)
        ..radius.land(face.radius);
      _give(mode, land: true);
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
          ..mix.aim(1, effect(HyperMotion.colour), _now);
      }
    }
    _n
      ..wash.aim(
        wash,
        effect(
          _pressed
              ? HyperMotion.pressIn
              : wash > _n.wash.x
              ? HyperMotion.hoverIn
              : _n.wash.x > 0.06
              ? HyperMotion.pressOut
              : HyperMotion.hoverOut,
        ),
        _now,
      )
      ..opacity.aim(face.opacity, effect(HyperMotion.pressIn), _now)
      ..line.aim(face.line, effect(HyperMotion.pressIn), _now)
      ..edge.aim(
        face.edge == null ? 0 : face.edgeWidth,
        effect(HyperMotion.pressIn),
        _now,
      )
      ..radius.aim(face.radius, effect(HyperMotion.pressIn), _now);
    _give(mode);
    _n.changed();
    _wake();
  }

  // The size and the tilt a press asks for. Under Reduce Motion a piece stays
  // where it is.
  void _give(RawMotionMode mode, {bool land = false}) {
    final give = _feel.give!;
    final still = mode != RawMotionMode.full;
    final down = _pressed && !still;
    final size = down && give.sinks ? widget.sink ?? 1 : 1.0;
    var rx = 0.0, ry = 0.0;
    if (down && widget.tilts && give.tilts) {
      final box = context.findRenderObject();
      final at = _pointer?.position;
      if (at != null && box is RenderBox && box.attached && box.hasSize) {
        final place = box.globalToLocal(at);
        final x = (place.dx / box.size.width - 0.5).clamp(-0.5, 0.5);
        final y = (place.dy / box.size.height - 0.5).clamp(-0.5, 0.5);
        const most = 16 * math.pi / 180;
        rx = -y * most;
        ry = x * most;
      }
    }
    if (land) {
      _n
        ..sink.land(size)
        ..rx.land(rx)
        ..ry.land(ry);
      return;
    }
    const s = HyperMotion.sink as RawSpringMotion;
    const t = HyperMotion.tilt as RawSpringMotion;
    _n
      ..sink.aim(size, s.spring, _now)
      ..rx.aim(rx, t.spring, _now)
      ..ry.aim(ry, t.spring, _now);
  }

  // The pointer moved: the tilt follows it, once a frame.
  void _lean() {
    if (_asked || !_pressed) return;
    _asked = true;
    SchedulerBinding.instance
      ..scheduleFrameCallback((_) {
        _asked = false;
        if (!mounted) return;
        _give(RawMotionScope.of(context));
        _wake();
      })
      ..ensureVisualUpdate();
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
    wash: widget.wash ?? HyperTheme.of(context).colors.wash,
    accent: _feel.accent ?? HyperTheme.of(context).colors.accent,
    isDark: HyperTheme.of(context).colors.isDark,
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
    required this.accent,
    required this.isDark,
    required this.lift,
    required this.corners,
    required this.overhang,
    required this.opacity,
    super.child,
  });

  final _Numbers numbers;
  final HyperFace face;
  final Color wash, accent;
  final bool isDark;
  final double lift;
  final HyperCorners corners;
  final EdgeInsets overhang;
  final Animation<double>? opacity;

  @override
  RenderHyperSurface createRenderObject(BuildContext context) =>
      RenderHyperSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderHyperSurface box) =>
      box._set(this);
}

/// Paints a [HyperSurface].
///
/// {@category Surfaces}
class RenderHyperSurface extends RenderProxyBox {
  RenderHyperSurface._(this._piece);

  _Piece _piece;
  final LayerHandle<TransformLayer> _tilt = LayerHandle();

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

  @override
  void dispose() {
    _tilt.layer = null;
    super.dispose();
  }

  Rect get _box => _piece.overhang.inflateRect(Offset.zero & size);

  @override
  Rect get paintBounds => _box.inflate(switch (_piece.face.lift) {
    HyperLift.none => 5,
    HyperLift.low => 40,
    HyperLift.high => 90,
  });

  Matrix4? get _transform {
    final n = _piece.numbers;
    if (n.sink.x == 1 && n.rx.x == 0 && n.ry.x == 0) return null;
    final middle = size.center(Offset.zero);
    return Matrix4.translationValues(middle.dx, middle.dy, 0)
      ..multiply(Matrix4.identity()..setEntry(3, 2, -1 / 900))
      ..scaleByDouble(n.sink.x, n.sink.x, 1, 1)
      ..rotateX(n.rx.x)
      ..rotateY(n.ry.x)
      ..translateByDouble(-middle.dx, -middle.dy, 0, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final own = _transform;
    if (own != null) transform.multiply(own);
    super.applyPaintTransform(child, transform);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final transform = _transform;
    if (transform == null) {
      _tilt.layer = null;
      _paint(context, offset);
    } else {
      _tilt.layer = context.pushTransform(
        needsCompositing,
        offset,
        transform,
        _paint,
        oldLayer: _tilt.layer,
      );
    }
  }

  void _paint(PaintingContext context, Offset offset) {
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
    final outline = HyperOutline(
      _box.shift(offset),
      math.max(0, n.radius.x),
      smooth: face.smooth,
      corners: _piece.corners,
    );
    final color = n.color;
    final alpha = color.a * shown;
    if (face.lift != HyperLift.none && _piece.lift > 0 && alpha > 0.002) {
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
      outline.draw(
        context.canvas,
        Paint()
          ..color = _piece.wash.withValues(alpha: n.wash.x.clamp(0.0, 1.0)),
      );
    }
    if (n.line.x > 0.01) {
      outline
          .deflate(-face.lineGap - 1.25)
          .draw(
            context.canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.5
              ..color = _piece.accent.withValues(
                alpha: _piece.accent.a * n.line.x.clamp(0.0, 1.0),
              ),
          );
    }
  }

  void _paintShadow(Canvas canvas, HyperOutline outline, double shown) {
    final dark = _piece.isDark;
    final high = _piece.face.lift == HyperLift.high;
    final glow = _piece.face.glow;
    final strength = shown * _piece.lift;
    final a = glow != null
        ? 0.28
        : high
        ? (dark ? 0.6 : 0.16)
        : (dark ? 0.5 : 0.10);
    final under = glow ?? const Color(0xFF000000);
    final box = outline.rect;
    HyperOutline moved(double y) => HyperOutline(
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
          ..addRect(box.inflate(120))
          ..addPath(outline.toPath(), Offset.zero),
      );
    moved(high ? 12 : 4).draw(
      canvas,
      Paint()
        ..color = under.withValues(alpha: math.min(a * strength, 1))
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          high ? 24 : (glow == null ? 11 : 8),
        ),
    );
    if (glow == null && !dark) {
      moved(0).draw(
        canvas,
        Paint()
          ..color = Color.fromRGBO(
            0,
            0,
            0,
            math.min((high ? 0.10 : 0.08) * strength, 1),
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5),
      );
    }
    canvas.restore();
    if (glow == null && dark) {
      outline
          .deflate(0.25)
          .draw(
            canvas,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.5
              ..color = Color.fromRGBO(
                255,
                255,
                255,
                math.min((high ? 0.10 : 0.08) * strength, 1),
              ),
          );
    }
  }
}
