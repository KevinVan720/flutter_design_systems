import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'face.dart';
import 'lamps.dart';
import 'motion.dart';
import 'program.dart';
import 'sight.dart';
import 'touch.dart';
import 'wall.dart';

/// One piece of Backlit, drawn behind [child]: a panel with a lamp behind it,
/// or an opening with its light inside.
///
/// Every part stands on one or more. It moves from wherever it is to each new
/// [face]. Its light falls on the nearest [BacklitWall] round it, and comes on
/// where something happens: under a pointer ([states] hovered or pressed, the
/// place from the nearest [BacklitTouch]), all round while its face has a lamp
/// or the keyboard's focus, and running round its edge while [busy]. A press
/// pushes it to the wall. While it is dark it is a rounded box in plain paint,
/// and nothing is drawn while nothing moves.
///
/// ```dart
/// BacklitSurface(
///   isWall: true,
///   face: BacklitFace(
///     fill: BacklitTheme.of(context).colors.panel,
///     radius: 26,
///     lamp: const BacklitLamp(power: 0.4, gap: 15),
///   ),
///   child: const Padding(padding: EdgeInsets.all(24), child: Text('Today')),
/// )
/// ```
///
/// {@category Light}
class BacklitSurface extends StatefulWidget {
  /// A piece with [face].
  const BacklitSurface({
    super.key,
    required this.face,
    this.states = const <WidgetState>{},
    this.effects,
    this.busy = false,
    this.isWall = false,
    this.over,
    this.opacity,
    this.overhang = EdgeInsets.zero,
    this.child,
  });

  /// How it looks in its [states].
  final BacklitFace face;

  /// Its states: hovered and pressed bring light to its edge.
  final Set<WidgetState> states;

  /// How much of its light shows; the theme's when null.
  final BacklitEffects? effects;

  /// Whether work goes on in it: light runs round its edge.
  final bool busy;

  /// Whether pieces with light of their own stand on it, as on a card: it is
  /// a [BacklitWall] for them.
  final bool isWall;

  /// For a piece that floats over the page (a menu, a dialog, a bar): the
  /// colour it floats over. It throws its light there, by itself, and not on
  /// the wall it was built on. Where several float side by side they share a
  /// [BacklitWall.clear].
  final Color? over;

  /// The opacity of the piece and its light, as a route opens; the child's is
  /// its own.
  final Animation<double>? opacity;

  /// How far a piece that floats [over] the page is drawn past [child], off the
  /// screen: a sheet's edge without its corners and its light.
  final EdgeInsets overhang;

  /// What stands on it.
  final Widget? child;

  @override
  State<BacklitSurface> createState() => _BacklitSurfaceState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<BacklitFace>('face', face))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('isWall', value: isWall, ifTrue: 'wall'));
  }
}

class _BacklitSurfaceState extends State<BacklitSurface>
    with SingleTickerProviderStateMixin {
  BacklitMotion? _motion;
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  BacklitPointer? _pointer;
  bool _runs = false;
  bool _instant = false;
  BacklitColors? _colors;
  // Looks again for a busy piece that is out of sight.
  Timer? _look;

  RenderBacklitSurface? get _render =>
      context.findRenderObject() as RenderBacklitSurface?;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pointer = BacklitTouch.maybeOf(context);
    if (pointer != _pointer) {
      _pointer?.removeListener(_pointerMoved);
      _pointer = pointer?..addListener(_pointerMoved);
    }
    _aim();
  }

  @override
  void didUpdateWidget(BacklitSurface old) {
    super.didUpdateWidget(old);
    _aim();
  }

  @override
  void dispose() {
    _pointer?.removeListener(_pointerMoved);
    _look?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  void _aim() {
    final states = widget.states;
    final off = states.contains(WidgetState.disabled);
    final theme = BacklitTheme.of(context);
    final goal = BacklitGoal(
      face: widget.face,
      lamps: widget.face.lamps ?? theme.lamps,
      effects: backlitEffectsOf(context, own: widget.effects),
      hovered: !off && states.contains(WidgetState.hovered),
      pressed: !off && states.contains(WidgetState.pressed),
      busy: widget.busy,
      still: rawReduceMotionOf(context),
    );
    _instant = RawMotionScope.of(context) == RawMotionMode.off;
    final motion = _motion;
    if (motion == null) {
      _motion = BacklitMotion(goal);
    } else {
      final before = motion.goal;
      if (before != goal) {
        motion.goal = goal;
        // A press that ended on the piece answers with light; one a scroll or
        // a drag took away does not.
        if (before.pressed && !goal.pressed && !off && !goal.still) {
          if (!(_pointer?.isDown ?? false)) motion.flash();
        }
        _wake();
      }
    }
    final colors = theme.colors;
    if (colors != _colors) {
      if (_colors != null) {
        _motion!.recolor();
        _render?.lightMoved();
      }
      _colors = colors;
    }
    // Nothing moves by itself on a page that is covered or out of sight.
    final runs =
        goal.busy &&
        !goal.still &&
        TickerMode.valuesOf(context).enabled &&
        BacklitSight.of(context) &&
        Visibility.of(context);
    if (runs != _runs) {
      _runs = runs;
      if (runs) _wake();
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

  void _wake() {
    if (_instant) {
      _motion!.land();
      _render?.lightMoved();
      return;
    }
    if (_ticker.isActive) return;
    _look?.cancel();
    _look = null;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final ms = (elapsed - _last).inMicroseconds / 1000;
    _last = elapsed;
    final motion = _motion!;
    final box = _render;
    final live = motion.step(ms);
    box?.lightMoved();
    if (live || elapsed == Duration.zero) return;
    if (!motion.runs || !_runs) {
      _ticker.stop();
    } else if (!(box?.isInView ?? false)) {
      _ticker.stop();
      _look = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (_render?.isInView ?? false) _wake();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final face = widget.face;
    final child = widget.child;
    return _Piece(
      motion: _motion!,
      colors: theme.colors,
      line: face.lamps == BacklitLamps.danger
          ? _dangerLine(theme.colors)
          : _motion!.goal.effects.light == 0
          ? theme.colors.ink
          : theme.focusLine,
      over: widget.over,
      opacity: widget.opacity,
      overhang: widget.overhang,
      isVisible: Visibility.of(context),
      devicePixelRatio: MediaQuery.maybeDevicePixelRatioOf(context) ?? 1,
      highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      child: widget.isWall && child != null
          ? BacklitWall(
              color: face.fill,
              radius: face.radius,
              isPainted: false,
              softness: face.isOpening ? 2 : 20,
              child: child,
            )
          : child,
    );
  }
}

// Red, and light enough to be seen on a dark button of the light look too.
Color _dangerLine(BacklitColors colors) => colors.isDark
    ? colors.danger
    : Color.lerp(colors.danger, BacklitLamps.danger.lower, 0.5)!;

class _Piece extends SingleChildRenderObjectWidget {
  const _Piece({
    required this.motion,
    required this.colors,
    required this.line,
    required this.over,
    required this.opacity,
    required this.overhang,
    required this.isVisible,
    required this.devicePixelRatio,
    required this.highContrast,
    required this.textDirection,
    super.child,
  });

  final BacklitMotion motion;
  final BacklitColors colors;
  final Color line;
  final Color? over;
  final Animation<double>? opacity;
  final EdgeInsets overhang;
  final bool isVisible;
  final double devicePixelRatio;
  final bool highContrast;
  final TextDirection textDirection;

  @override
  RenderBacklitSurface createRenderObject(BuildContext context) =>
      RenderBacklitSurface._(this);

  @override
  void updateRenderObject(BuildContext context, RenderBacklitSurface box) =>
      box._set(this);
}

/// Paints a [BacklitSurface]: its box in plain paint, and the light in it when
/// it is an opening. The light round it is painted by the [RenderBacklitWall]
/// it stands on, or by itself when it floats over the page.
///
/// {@category Light}
class RenderBacklitSurface extends RenderProxyBox implements BacklitLit {
  RenderBacklitSurface._(this._look);

  _Piece _look;
  RenderBacklitWall? _wall;

  BacklitMotion get _motion => _look.motion;
  BacklitFace get _face => _motion.goal.face;

  void _set(_Piece look) {
    final old = _look;
    _look = look;
    if (look.opacity != old.opacity && attached) {
      old.opacity?.removeListener(lightMoved);
      look.opacity?.addListener(lightMoved);
      markNeedsPaint();
    }
    if (look.overhang != old.overhang) markNeedsLayout();
    if ((look.over == null) != (old.over == null) && attached) {
      _leaveWall();
      _findWall();
      markNeedsPaint();
    }
    if (look.colors != old.colors ||
        look.line != old.line ||
        look.over != old.over ||
        look.isVisible != old.isVisible ||
        look.devicePixelRatio != old.devicePixelRatio ||
        look.highContrast != old.highContrast ||
        look.textDirection != old.textDirection) {
      markNeedsPaint();
      _wall?.lightMoved();
    }
    lightMoved();
  }

  void _findWall() {
    final wall = RenderBacklitWall.of(this);
    if (wall == null || _look.over != null && !wall.isClear) return;
    _wall = wall..add(this);
  }

  // It throws its light by itself, with no wall to do so.
  bool get _throws => _look.over != null && _wall == null;

  void _leaveWall() {
    _wall?.remove(this);
    _wall = null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _look.opacity?.addListener(lightMoved);
    _findWall();
  }

  @override
  void detach() {
    _look.opacity?.removeListener(lightMoved);
    _leaveWall();
    super.detach();
  }

  @override
  void dispose() {
    _inside?.dispose();
    _outside?.dispose();
    _thrown?.dispose();
    _picture.layer = null;
    _halo.layer = null;
    super.dispose();
  }

  /// Whether some of it is in sight: drawn, and not scrolled or clipped away.
  bool get isInView => _look.isVisible && backlitInView(this);

  // The program's own copy for each of its two pictures: a shader keeps the
  // numbers it was last given.
  ui.FragmentShader? _inside, _outside;

  // Its face and its own light, each in a picture of its own once they move.
  final LayerHandle<PictureLayer> _picture = LayerHandle<PictureLayer>();
  final LayerHandle<PictureLayer> _halo = LayerHandle<PictureLayer>();
  bool _apart = false;

  @override
  bool get alwaysNeedsCompositing => _apart;

  // The light it throws on a wall, with the numbers it was drawn from.
  ui.Picture? _thrown;
  final Float32List _drawn = Float32List(BacklitNumbers.count);
  Object? _seen;
  bool _asked = false;

  double get _whole =>
      _motion.opacity * (_look.opacity?.value ?? 1).clamp(0.0, 1.0);

  double get _corner => math.min(_face.radius, _drawnSize.shortestSide / 2);

  // The box as it is drawn, from the piece's own top left.
  Size get _drawnSize => _look.overhang.inflateSize(size);

  Rect _drawnAt(Offset offset) =>
      (offset - _look.overhang.topLeft) & _drawnSize;

  bool get _isReady => BacklitProgram.programOrNull != null;

  // What an opening's light spills on the wall round it.
  static const double _spill = 0.26;
  static const double _spillGap = 5;

  double get _outsidePower =>
      _face.isOpening ? _motion.light * _motion.on * _spill : _motion.shine;

  bool get _litInside =>
      _face.isOpening &&
      _isReady &&
      _motion.light > 0.003 &&
      _motion.shine + _motion.on > 0.003;

  @override
  RenderBox get box => this;

  @override
  bool get shines =>
      _isReady && _look.isVisible && _outsidePower > 0.004 && _whole > 0.004;

  double get _gap => _face.isOpening ? _spillGap : math.max(_motion.gap, 1.5);

  @override
  double get reach {
    final gap = _face.isOpening
        ? _spillGap
        : _face.distance * _motion.goal.effects.gap!;
    final far = 0.35 + 0.65 * _motion.goal.effects.reach!;
    return math.min(gap * 8 + 20, 150) * far;
  }

  // Everything of the face that moves: when it is the same, nothing of the
  // piece is painted again.
  Object get _state {
    final m = _motion;
    final box = (m.red, m.green, m.blue, m.alpha, _whole, m.line, _face);
    return _face.isOpening
        ? (
            box,
            (m.light, m.power, m.touch, m.busy, m.gap, m.on, m.level),
            (m.follow, m.head, Object.hashAll(m.colors)),
          )
        : box;
  }

  /// Draws the light again as its numbers now stand, and the face when it
  /// moved.
  void lightMoved() {
    if (!attached || !hasSize) return;
    if (_throws) {
      if (_apart && (_halo.layer?.attached ?? false)) {
        _halo.layer!.picture = _recordHalo();
        owner!.requestVisualUpdate();
      } else if (shines) {
        _setApart();
      }
    } else {
      _wall?.lightMoved();
    }
    final state = _state;
    if (state == _seen) return;
    _seen = state;
    final picture = _picture.layer;
    if (!_apart) {
      _setApart();
    } else if (picture != null && picture.attached) {
      picture.picture = _recordFace();
      owner!.requestVisualUpdate();
    } else {
      markNeedsPaint();
    }
  }

  void _setApart() {
    if (!_apart) {
      _apart = true;
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  @override
  void performLayout() {
    super.performLayout();
    final first = _motion.size.isEmpty;
    _motion.size = size;
    if (first) {
      _motion.land();
      _seen = _state;
    }
    if (_litInside && !_apart) {
      _apart = true;
      markNeedsCompositingBitsUpdate();
    }
    if (shines) _wall?.lightMoved();
  }

  @override
  Rect get paintBounds =>
      _drawnAt(Offset.zero)
          .inflate(_throws ? reach : (_motion.line > 0 ? _lineGap + 3 : 0));

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!size.isEmpty) {
      if (!_asked && !_isReady) {
        _asked = true;
        BacklitProgram.load().then((program) {
          if (program == null || !attached) return;
          markNeedsPaint();
          _wall?.lightMoved();
        });
      }
      _seen = _state;
      if (_apart) {
        if (_throws) {
          final halo = PictureLayer(paintBounds.shift(offset));
          _halo.layer = halo;
          _offset = offset;
          halo.picture = _recordHalo();
          context.addLayer(halo);
        }
        final layer = PictureLayer(_drawnAt(offset));
        _picture.layer = layer;
        _offset = offset;
        layer.picture = _recordFace();
        context.addLayer(layer);
      } else {
        _picture.layer = null;
        _halo.layer = null;
        if (_throws && shines) _paintHalo(context.canvas, offset);
        _paintFace(context.canvas, offset);
      }
    }
    super.paint(context, offset);
  }

  Offset _offset = Offset.zero;

  ui.Picture _recordFace() {
    final recorder = ui.PictureRecorder();
    _paintFace(Canvas(recorder), _offset);
    return recorder.endRecording();
  }

  ui.Picture _recordHalo() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    if (shines) _paintHalo(canvas, _offset);
    return recorder.endRecording();
  }

  void _paintFace(Canvas canvas, Offset offset) {
    final m = _motion;
    final face = _face;
    final a = _whole * m.alpha;
    final rect = _drawnAt(offset);
    final corner = Radius.circular(_corner);
    final box = RRect.fromRectAndRadius(rect, corner);
    if (a > 0.002) {
      if (_litInside) {
        _paintInside(canvas, rect, a);
      } else {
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
        if (face.isOpening && m.on > 0.002) {
          final value = face.value ?? _look.colors.value;
          canvas.drawRRect(
            RRect.fromRectAndRadius(_filled(rect), corner),
            Paint()..color = value.withValues(alpha: value.a * a * m.on),
          );
        }
      }
    }
    final c = _look.colors;
    // With more contrast asked for, every piece has an edge.
    final line = _look.highContrast && a > 0.002
        ? Color.lerp(c.wall, c.ink, 0.6)
        : null;
    // Work under way without light runs along the edge, which makes room.
    final works = m.goal.busy && m.busy + m.power > 0.003 && m.light < 0.003;
    if (face.edge ?? line case final color?) {
      canvas.drawRRect(
        box.deflate(backlitEdgeLine / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = backlitEdgeLine
          ..color = color.withValues(
            alpha: color.a * _whole * (works ? 0.35 : 1),
          ),
      );
    } else if (face.rim case final color? when m.on < 0.998) {
      canvas.drawRRect(
        box.deflate(backlitEdgeLine / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = backlitEdgeLine
          ..color = color.withValues(alpha: color.a * _whole * (1 - m.on)),
      );
    }
    if (works) _paintRunner(canvas, box);
    if (m.line * _whole > 0.002) {
      final width = _look.highContrast ? 3.0 : 2.0;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = _look.line.withValues(alpha: _whole * m.line);
      // On a full opening the line would be light on light, and on an edge it
      // couldn't be told from it: it stands round them, the wall between.
      final out = face.edge != null
          ? 1.0
          : face.isOpening
          ? m.on
          : 0.0;
      if (out > 0.002) {
        const gap = _lineGap;
        canvas.drawRRect(
          box.inflate(gap / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = gap
            ..color = (_wall?.color ?? c.wall).withValues(
              alpha: _whole * m.line * out,
            ),
        );
      }
      canvas.drawRRect(
        box.inflate(ui.lerpDouble(-width / 2, _lineGap + width / 2, out)!),
        paint,
      );
    }
  }

  // The wall seen between a piece and the line of focus round it.
  static const double _lineGap = 2;

  // The part of an opening that is full of light.
  Rect _filled(Rect rect) {
    final share = _motion.level;
    final r = _corner;
    if (_face.isUpward) {
      final h = math.max(rect.height * share, r * 2);
      return Rect.fromLTRB(rect.left, rect.bottom - h, rect.right, rect.bottom);
    }
    final w = math.max(rect.width * share, r * 2);
    return _look.textDirection == TextDirection.rtl
        ? Rect.fromLTRB(rect.right - w, rect.top, rect.right, rect.bottom)
        : Rect.fromLTWH(rect.left, rect.top, w, rect.height);
  }

  // Work goes on, without light: a short line runs round the edge. When
  // nothing may move, the edge is a row of dashes.
  void _paintRunner(Canvas canvas, RRect box) {
    final m = _motion;
    final c = _look.colors;
    // Ink, or what is read on a piece as dark as the ink.
    final face = Color.from(alpha: 1, red: m.red, green: m.green, blue: m.blue);
    final isInk =
        m.alpha > 0.5 &&
        (face.computeLuminance() - c.ink.computeLuminance()).abs() < 0.15;
    final ink = isInk ? c.onEclipse : c.ink;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final path = (Path()..addRRect(box.deflate(1))).computeMetrics().single;
    final whole = path.length;
    if (!m.runs) {
      final dash = whole / math.max(1, (whole / 9).round());
      paint
        ..strokeCap = StrokeCap.butt
        ..color = ink.withValues(alpha: _whole);
      for (var at = 0.0; at < whole - 0.5; at += dash) {
        canvas.drawPath(path.extractPath(at, at + dash * 0.5), paint);
      }
      return;
    }
    final from = m.head * whole;
    const steps = 6;
    final step = whole * 0.3 / steps;
    for (var i = 0; i < steps; i++) {
      // Faint at its tail, strong at its head.
      final start = (from - (i + 1) * step) % whole;
      paint
        ..strokeCap = i == 0 ? StrokeCap.round : StrokeCap.butt
        ..color = ink.withValues(alpha: _whole * m.busy * (1 - i / steps));
      canvas.drawPath(path.extractPath(start, start + step), paint);
      if (start + step > whole) {
        canvas.drawPath(path.extractPath(0, start + step - whole), paint);
      }
    }
  }

  static final BacklitNumbers _numbers = BacklitNumbers();

  double get _touchRadius => (size.shortestSide * 0.6).clamp(22.0, 90.0);

  void _lamps(BacklitNumbers n) {
    final effects = _motion.goal.effects;
    n.lamps(_motion.colors, effects.upper!, effects.lower!);
  }

  void _paintInside(Canvas canvas, Rect rect, double opacity) {
    final shader = _inside ??= BacklitProgram.programOrNull!.fragmentShader();
    final m = _motion;
    final face = _face;
    final both = face.hasBothLamps ? 1.0 : 0.12;
    final n = _numbers;
    _lamps(n);
    n
      ..box(rect.center.dx, rect.center.dy, rect.width / 2, rect.height / 2)
      ..shape(_corner, _look.devicePixelRatio, opacity, inside: true)
      ..wall(m.red, m.green, m.blue, pale: !_look.colors.isDark)
      ..glow(m.power, math.min(_gap2, size.shortestSide * 0.35), 0, 1)
      ..touch(
        m.follow.dx - size.width / 2,
        m.follow.dy - size.height / 2,
        m.touch,
        _touchRadius,
      )
      ..run(m.head, m.busy, both, rtl: _look.textDirection == TextDirection.rtl)
      ..level(m.on, m.level, m.light, upward: face.isUpward)
      ..noOutline(1)
      ..view(_none)
      ..write(shader);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = shader
        ..isAntiAlias = false,
    );
  }

  double get _gap2 => math.max(_motion.gap, 1.5);

  static final BacklitEdges _none = BacklitEdges();

  // The numbers of the light round the piece whose top left is at [at], on a
  // wall of [color].
  void _throw(BacklitNumbers n, Offset at, Color color, double opacity) {
    final m = _motion;
    final face = _face;
    final gap = _gap;
    final rest = face.isOpening ? gap : face.distance * m.goal.effects.gap!;
    // Pushed to the wall the light is narrower and brighter.
    final closer = math.pow(math.max(rest / gap, 1), 0.55).toDouble();
    final whole = _drawnAt(at);
    final rect = face.isOpening ? _filled(whole) : whole;
    final lit = face.isOpening;
    _lamps(n);
    n
      ..box(rect.center.dx, rect.center.dy, rect.width / 2, rect.height / 2)
      ..shape(_corner, _look.devicePixelRatio, opacity, inside: false)
      ..wall(color.r, color.g, color.b, pale: color.computeLuminance() > 0.35)
      ..glow(
        lit ? m.on * _spill : m.power,
        gap,
        reach,
        math.max(m.goal.effects.reach!, 0.05),
      )
      ..touch(
        m.follow.dx - size.width / 2,
        m.follow.dy - size.height / 2,
        lit ? 0 : m.touch,
        _touchRadius,
      )
      ..run(
        m.head,
        lit ? 0 : m.busy,
        lit && !face.hasBothLamps ? 0.12 : 1,
        rtl: _look.textDirection == TextDirection.rtl,
      )
      ..level(lit ? 1 : 0, 0, m.light * closer, upward: false);
  }

  @override
  ui.Picture? lightOn(RenderBacklitWall wall, BacklitPlace place) {
    final n = _numbers;
    final far = reach;
    _throw(n, Offset.zero, wall.color, _whole * place.opacity);
    final light = (Offset.zero & size).inflate(far);
    final outline = place.outline;
    final within = outline.deflate(wall.softness);
    if (!wall.isBounded ||
        within.contains(light.topLeft) && within.contains(light.bottomRight)) {
      n.noOutline(_soft);
    } else {
      n.outline(
        outline.center.dx,
        outline.center.dy,
        outline.width / 2,
        outline.height / 2,
        math.min(wall.radius, outline.shortestSide / 2),
        wall.softness,
      );
    }
    n.view(place.edges);
    // Its picture is good until a number of it changes, wherever it scrolls.
    final before = _thrown;
    if (before != null && listEquals(_drawn, n.values)) return before;
    _drawn.setAll(0, n.values);
    final recorder = ui.PictureRecorder();
    _drawRound(Canvas(recorder), n, Offset.zero & size, far);
    before?.dispose();
    return _thrown = recorder.endRecording();
  }

  void _paintHalo(Canvas canvas, Offset offset) {
    final n = _numbers;
    _throw(n, offset, _look.over!, _whole);
    n
      ..noOutline(_soft)
      ..view(_none);
    _drawRound(canvas, n, _drawnAt(offset), reach);
  }

  // Four strips round the part of the piece that is surely covered.
  void _drawRound(Canvas canvas, BacklitNumbers n, Rect rect, double far) {
    final shader = _outside ??= BacklitProgram.programOrNull!.fragmentShader();
    n.write(shader);
    final paint = Paint()
      ..shader = shader
      ..isAntiAlias = false;
    final all = rect.inflate(far);
    final inner = rect.deflate(_corner * 0.3 + 2);
    if (inner.width < 24 || inner.height < 12) {
      canvas.drawRect(all, paint);
      return;
    }
    canvas
      ..drawRect(Rect.fromLTRB(all.left, all.top, all.right, inner.top), paint)
      ..drawRect(
        Rect.fromLTRB(all.left, inner.top, inner.left, inner.bottom),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(inner.right, inner.top, all.right, inner.bottom),
        paint,
      )
      ..drawRect(
        Rect.fromLTRB(all.left, inner.bottom, all.right, all.bottom),
        paint,
      );
  }

  // How softly light ends at an edge.
  static const double _soft = 20;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('shines', value: shines, ifTrue: 'lit'))
      ..add(DiagnosticsProperty<BacklitFace>('face', _face));
  }
}

/// How wide a line round a piece is, where a colour says something, in logical
/// pixels. Not exported.
const double backlitEdgeLine = 1.5;
