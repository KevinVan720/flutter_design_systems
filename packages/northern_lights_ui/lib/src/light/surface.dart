import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/effects.dart';
import '../theme/theme.dart';
import 'drift.dart';
import 'face.dart';
import 'lights.dart';
import 'motion.dart';
import 'patches.dart';
import 'program.dart';
import 'touch.dart';

/// One piece of Northern Lights: a rounded box in a neutral grey whose edge
/// holds colours, drawn behind [child].
///
/// Every part stands on one or more. It moves from wherever it is to each new
/// [face], and shows its colours where something happens: under a pointer
/// ([states] hovered or pressed, the place from the nearest [AuroraTouch]),
/// along the ring a press sends out, round the whole edge while [busy], and
/// from its lower edge where its face has a flare. While it is grey it is a
/// box and a hairline in plain paint, and nothing is drawn while nothing
/// moves.
///
/// ```dart
/// AuroraSurface(
///   face: AuroraTheme.of(context).colors.panelFace,
///   child: const Padding(padding: EdgeInsets.all(20), child: Text('Today')),
/// )
/// ```
///
/// {@category Light}
class AuroraSurface extends StatefulWidget {
  /// A piece with [face].
  const AuroraSurface({
    super.key,
    required this.face,
    this.states = const <WidgetState>{},
    this.effects,
    this.busy = false,
    this.running = false,
    this.caret,
    this.seed,
    this.opacity,
    this.child,
  });

  /// How it looks in its [states].
  final AuroraFace face;

  /// Its states: hovered and pressed open its edge.
  final Set<WidgetState> states;

  /// How much of its light shows; the theme's when null.
  final AuroraEffects? effects;

  /// Whether work goes on in it: its light runs round its edge.
  final bool busy;

  /// Whether it stands for something that goes on (a running timer): its
  /// colours drift, thirty steps a second.
  final bool running;

  /// Where a text caret stands, from the piece's left edge: its flare stands
  /// under it.
  final ValueListenable<double?>? caret;

  /// Where along the edge its colours stand; by its place on the page when
  /// null.
  final double? seed;

  /// The opacity of the box and its light, as a route opens; the child's is
  /// its own.
  final Animation<double>? opacity;

  /// What stands on it.
  final Widget? child;

  @override
  State<AuroraSurface> createState() => _AuroraSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraFace>('face', face))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('running', value: running, ifTrue: 'running'));
  }
}

class _AuroraSurfaceState extends State<AuroraSurface>
    with SingleTickerProviderStateMixin {
  AuroraMotion? _motion;
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  AuroraPointer? _pointer;
  bool _drifts = false;
  bool _instant = false;

  RenderAuroraSurface? get _render =>
      context.findRenderObject() as RenderAuroraSurface?;

  @override
  void initState() {
    super.initState();
    widget.caret?.addListener(_caretMoved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pointer = AuroraTouch.maybeOf(context);
    if (pointer != _pointer) {
      _pointer?.removeListener(_pointerMoved);
      _pointer = pointer?..addListener(_pointerMoved);
    }
    _aim();
  }

  @override
  void didUpdateWidget(AuroraSurface old) {
    super.didUpdateWidget(old);
    if (old.caret != widget.caret) {
      old.caret?.removeListener(_caretMoved);
      widget.caret?.addListener(_caretMoved);
    }
    _aim();
  }

  @override
  void dispose() {
    widget.caret?.removeListener(_caretMoved);
    _pointer?.removeListener(_pointerMoved);
    AuroraDrift.remove(_drift);
    _ticker.dispose();
    super.dispose();
  }

  void _aim() {
    final theme = AuroraTheme.of(context);
    final mode = RawMotionScope.of(context);
    final states = widget.states;
    final off = states.contains(WidgetState.disabled);
    final goal = AuroraGoal(
      face: widget.face,
      effects: AuroraEffects.full.merge(widget.effects ?? theme.effects),
      hovered: !off && states.contains(WidgetState.hovered),
      pressed: !off && states.contains(WidgetState.pressed),
      busy: widget.busy,
      running: widget.running,
      still: rawReduceMotionOf(context),
    );
    _instant = mode == RawMotionMode.off;
    final motion = _motion;
    if (motion == null) {
      _motion = AuroraMotion(goal)..caret = widget.caret?.value;
    } else {
      final before = motion.goal;
      if (before != goal) {
        motion.goal = goal;
        // A press that ended on the piece goes out along its edge; one a
        // scroll or a drag took away does not.
        if (before.pressed && !goal.pressed && !off) {
          if (!(_pointer?.isDown ?? false)) motion.spread(_place());
        }
        _wake();
      }
    }
    final drifts =
        goal.running &&
        !goal.still &&
        goal.effects.light! > 0 &&
        goal.effects.drift! > 0 &&
        TickerMode.valuesOf(context).enabled;
    if (drifts != _drifts) {
      _drifts = drifts;
      if (drifts) {
        AuroraDrift.add(_drift);
      } else {
        AuroraDrift.remove(_drift);
      }
    }
  }

  // The pointer from the piece's own top left.
  Offset? _place() {
    final at = _pointer?.position;
    final box = _render;
    if (at == null || box == null || !box.attached || !box.hasSize) return null;
    return box.globalToLocal(at);
  }

  void _pointerMoved() {
    final motion = _motion!;
    motion.pointer = _place();
    if (widget.states.contains(WidgetState.hovered) ||
        widget.states.contains(WidgetState.pressed) ||
        motion.touch > 0) {
      _wake();
    }
  }

  void _caretMoved() {
    _motion?.caret = widget.caret?.value;
    _wake();
  }

  void _wake() {
    if (_instant) {
      _motion!.land();
      _render?.lightMoved();
      return;
    }
    if (_ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final ms = (elapsed - _last).inMicroseconds / 1000;
    _last = elapsed;
    final live = _motion!.step(ms);
    _render?.lightMoved();
    if (!live && elapsed > Duration.zero) _ticker.stop();
  }

  void _drift(double ms) {
    if (_ticker.isActive) return;
    final box = _render;
    if (box == null || !box.isShown) return;
    _motion!.drift(ms);
    box.lightMoved();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    return _Piece(
      motion: _motion!,
      lights: widget.face.lights ?? theme.lights,
      isDay: !theme.colors.isNight,
      radius: widget.face.radius,
      lift: widget.face.lift,
      seed: widget.seed,
      opacity: widget.opacity,
      devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: widget.child,
    );
  }
}

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.motion,
    required this.lights,
    required this.isDay,
    required this.radius,
    required this.lift,
    required this.seed,
    required this.opacity,
    required this.devicePixelRatio,
    required this.textDirection,
    super.child,
  });

  final AuroraMotion motion;
  final AuroraLights lights;
  final bool isDay;
  final double radius;
  final double lift;
  final double? seed;
  final Animation<double>? opacity;
  final double devicePixelRatio;
  final TextDirection textDirection;

  @override
  RenderAuroraSurface createRenderObject(BuildContext context) =>
      RenderAuroraSurface._(motion).._set(this);

  @override
  void updateRenderObject(BuildContext context, RenderAuroraSurface box) =>
      box._set(this);
}

/// Paints an [AuroraSurface]: its box and hairline in plain paint, and its
/// light, when it has any, in a picture of its own, so that light that moves
/// draws nothing else again.
///
/// {@category Light}
class RenderAuroraSurface extends RenderProxyBox {
  RenderAuroraSurface._(this._motion);

  final AuroraMotion _motion;
  AuroraLights _lights = AuroraLights.boreal;
  bool _isDay = false;
  double _radius = 0;
  double _lift = 0;
  double? _seed;
  Animation<double>? _opacity;
  double _dpr = 1;
  TextDirection _direction = TextDirection.ltr;

  void _set(_Piece piece) {
    if (piece.opacity != _opacity) {
      if (attached) _opacity?.removeListener(lightMoved);
      _opacity = piece.opacity;
      if (attached) _opacity?.addListener(lightMoved);
      markNeedsPaint();
    }
    if (piece.lights == _lights &&
        piece.isDay == _isDay &&
        piece.radius == _radius &&
        piece.lift == _lift &&
        piece.seed == _seed &&
        piece.devicePixelRatio == _dpr &&
        piece.textDirection == _direction) {
      return;
    }
    _lights = piece.lights;
    _isDay = piece.isDay;
    _radius = piece.radius;
    _lift = piece.lift;
    if (piece.seed != _seed) _own = null;
    _seed = piece.seed;
    _dpr = piece.devicePixelRatio;
    _direction = piece.textDirection;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _opacity?.addListener(lightMoved);
  }

  @override
  void detach() {
    _opacity?.removeListener(lightMoved);
    super.detach();
  }

  static final AuroraNumbers _numbers = AuroraNumbers();
  ui.FragmentShader? _shader;
  // The piece's own picture while it is lit or on its way.
  PictureLayer? _picture;
  Offset _offset = Offset.zero;
  bool _asked = false;
  // Where along the edge its colours stand, set when it is first lit.
  double? _own;

  /// Whether the piece is on the screen as last drawn.
  bool get isShown => attached && (_picture?.attached ?? false);

  // It keeps a picture of its own while its light can move.
  bool _apart = false;

  @override
  bool get alwaysNeedsCompositing => _apart;

  /// Draws the light again as its numbers now stand, and nothing else.
  void lightMoved() {
    if (!attached || !hasSize) return;
    final lit = _motion.lit && AuroraProgram.programOrNull != null;
    if (lit != _apart) {
      _apart = lit;
      markNeedsCompositingBitsUpdate();
      markNeedsPaint();
      return;
    }
    final picture = _picture;
    if (!lit || picture == null || !picture.attached) {
      markNeedsPaint();
      return;
    }
    picture.picture = _record();
    owner?.requestVisualUpdate();
  }

  @override
  void performLayout() {
    super.performLayout();
    final first = _motion.size.isEmpty;
    _motion.size = size;
    if (first) _motion.land();
    final lit = _motion.lit && AuroraProgram.programOrNull != null;
    if (lit != _apart) {
      _apart = lit;
      markNeedsCompositingBitsUpdate();
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    _picture = null;
    super.dispose();
  }

  @override
  Rect get paintBounds => (Offset.zero & size).inflate(_lift * 3);

  @override
  void paint(PaintingContext context, Offset offset) {
    _offset = offset;
    if (!size.isEmpty) {
      if (!_asked && AuroraProgram.programOrNull == null) {
        _asked = true;
        AuroraProgram.load().then((program) {
          if (program != null) lightMoved();
        });
      }
      if (_lift > 0) _paintShadow(context.canvas);
      if (_apart) {
        final layer = _picture = PictureLayer(paintBounds.shift(offset));
        layer.picture = _record();
        context.addLayer(layer);
      } else {
        _picture = null;
        _paintBox(context.canvas);
      }
    }
    super.paint(context, offset);
  }

  double get _alpha =>
      _motion.opacity * _motion.alpha * (_opacity?.value ?? 1).clamp(0.0, 1.0);

  double get _corner => math.min(_radius, size.shortestSide / 2);

  void _paintShadow(Canvas canvas) {
    final a = _alpha * (_isDay ? 0.18 : 0.6);
    if (a <= 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        (_offset & size).shift(Offset(0, _lift * 0.4)),
        Radius.circular(_corner),
      ),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, a)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, _lift * 1.2),
    );
  }

  // The piece without light: a rounded box, its hairline and the line of
  // focus.
  void _paintBox(Canvas canvas) {
    final m = _motion;
    final a = _alpha;
    if (a <= 0.002) return;
    final box = RRect.fromRectAndRadius(
      _offset & size,
      Radius.circular(_corner),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..color = Color.from(
          alpha: a,
          red: m.red,
          green: m.green,
          blue: m.blue,
        ),
    );
    void stroke(double width, double shade, double alpha) {
      canvas.drawRRect(
        box.deflate(width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = Color.from(
            alpha: alpha.clamp(0.0, 1.0),
            red: shade,
            green: shade,
            blue: shade,
          ),
      );
    }

    if (m.hairline > 0.001) {
      // White over the grey by just the share that adds the hairline to it.
      final grey = (m.red + m.green + m.blue) / 3;
      stroke(
        1,
        _isDay ? 0.05 : 1,
        a * (_isDay ? m.hairline : m.hairline / math.max(1 - grey, 0.05)),
      );
    }
    if (m.line > 0.001) {
      stroke(auroraFocusLine, _isDay ? 0.07 : 0.93, a * m.line);
    }
  }

  ui.Picture _record() {
    final recorder = ui.PictureRecorder();
    final rect = _offset & size;
    final canvas = Canvas(recorder);
    _paintLight(canvas, rect);
    return recorder.endRecording();
  }

  void _paintLight(Canvas canvas, Rect rect) {
    final shader = _shader ??= AuroraProgram.programOrNull!.fragmentShader();
    final m = _motion;
    final n = _numbers;
    final w = size.width;
    final h = size.height;
    final r = _corner;
    final rise = m.goal.effects.rise ?? 1;
    final set = auroraLinear(_lights);
    final seed = _own ??= _seed ?? _placeSeed();
    n
      ..box(rect.center.dx, rect.center.dy, w / 2, h / 2)
      ..shape(r, _dpr, _alpha, day: _isDay)
      ..fill(m.red, m.green, m.blue, m.light)
      ..edge(m.hairline, m.line, auroraFocusLine, m.open)
      ..touch(
        m.follow.dx - w / 2,
        m.follow.dy - h / 2,
        m.touch,
        (math.min(w, h) * 1.15).clamp(34.0, 150.0) *
            (1 + 0.35 * ((m.touch - 0.62) / 0.4).clamp(0.0, 1.0)),
      )
      ..ring(m.middle.dx - w / 2, m.middle.dy - h / 2, m.reach, m.ring)
      ..noClip()
      ..edges = 0
      ..rays = 0;
    if (m.open + m.touch + m.ring + m.busy > 0.003) {
      auroraPatches(n, w, h, r, seed, m.phase, rise, set);
    }
    final shape = m.shape;
    if (shape != null && m.flare > 0.001) {
      if (shape.followsEnd) {
        final reversed = _direction == TextDirection.rtl;
        auroraTail(n, w, m.phase, set, reversed: reversed);
        n
          ..head(m.head, m.busy, m.flare, below: true)
          ..hot((reversed ? -1 : 1) * w / 2, 16, 0, 0)
          ..arc(10, 5.2);
      } else {
        final share = shape.at.resolve(_direction).x;
        final most = shape.maxWidth;
        var half = w / 2;
        if (most != null) half = math.min(half, most / 2);
        half = math.max(10, half * shape.width);
        final arc = shape.arc * (m.goal.effects.arc ?? 1) * m.flare;
        final x =
            share * w / 2 +
            m.at +
            (arc > 0 ? math.min(60, half * 0.1) * math.sin(m.phase * 0.42) : 0);
        auroraRays(
          n,
          x,
          half,
          (shape.height ?? math.min(64, h * 0.62)) *
              m.grown *
              math.max(rise, 0.05),
          seed,
          m.phase,
          shape.fold,
          shape.shift,
          set,
        );
        n
          ..head(m.head, m.busy, m.flare, below: !shape.fromTop)
          ..hot(
            x,
            half * 0.42,
            0.85 * shape.white,
            arc * (1 + 0.10 * math.sin(m.phase * 0.8)),
          )
          ..arc(half * 0.40, 5.2);
      }
    } else {
      n
        ..head(m.head, m.busy, 0, below: true)
        ..hot(0, 1, 0, 0)
        ..arc(1, 1);
    }
    n.write(shader);
    canvas.drawRect(
      rect.inflate(1),
      Paint()
        ..shader = shader
        ..isAntiAlias = false,
    );
  }

  // Two pieces side by side show different colours, and one shows the same
  // ones each time.
  double _placeSeed() {
    final at = localToGlobal(Offset.zero);
    return ((at.dx * 0.13 + at.dy * 0.21).round() % 97).toDouble();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('lit', value: _motion.lit, ifTrue: 'lit'))
      ..add(DiagnosticsProperty<AuroraFace>('face', _motion.goal.face));
  }
}

/// How wide the line of keyboard focus is, in logical pixels.
const double auroraFocusLine = 1.6;
