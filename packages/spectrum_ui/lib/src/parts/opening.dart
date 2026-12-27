import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import 'common.dart';

/// The side of a control on which a tooltip or a popover stands; it takes the
/// other side where there is no room.
///
/// {@category Overlays}
enum SpectrumPlacement {
  /// Over it.
  top(RawPopoverSide.above),

  /// Under it.
  bottom(RawPopoverSide.below),

  /// Before it in the reading direction.
  start(RawPopoverSide.start),

  /// After it in the reading direction.
  end(RawPopoverSide.end);

  const SpectrumPlacement(this._side);

  final RawPopoverSide _side;
}

/// The side [placement] means. Not exported.
RawPopoverSide spectrumSideOf(SpectrumPlacement placement) => placement._side;

// How what stands over a page comes and goes. Not exported.

/// A menu or a popover: from 4 nearer to what opened it.
const RawMotion spectrumOpeningMotion = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  reverseDuration: Duration(milliseconds: 200),
  curve: Curves.ease,
  reverseCurve: spectrumEaseIn,
);

/// What a dialog comes in over a page on: the page darkens in a quarter of a
/// second, and the dialog follows [wait] later in as long, 20 lower at first.
/// Both leave at once and faster. Where the reader asked for less movement the
/// whole fades. Not exported.
class SpectrumDialogRoute<T> extends RawModalDialogRoute<T> {
  /// Opens what [builder] builds.
  SpectrumDialogRoute({
    required super.builder,
    super.isAlert,
    super.semanticLabel,
    super.barrierDismissible,
    required this.scrim,
    this.wait = const Duration(milliseconds: 160),
  });

  static const Duration _in = Duration(milliseconds: 250);
  static const Duration _out = Duration(milliseconds: 130);

  /// The colour the page darkens with.
  final Color scrim;

  /// How long after the page the dialog starts.
  final Duration wait;

  // Whether it only fades.
  bool _still = false;

  // How far it had come when it was closed.
  double? _turn;

  late final Animation<double> _shade = _Share(
    this,
    Duration.zero,
    isPage: true,
  );

  /// How much of the dialog shows.
  late final Animation<double> fade = _Share(this, wait);

  /// How near the dialog is to its place, where it stays as it leaves.
  late final Animation<double> rise = _Share(this, wait, stays: true);

  @override
  Color? get barrierColor => null;

  @override
  Simulation createSimulation({required bool forward}) {
    final spring = super.createSimulation(forward: forward);
    _still = rawReduceMotionOf(navigator!.context);
    _turn = forward ? null : controller!.value;
    if (_still) return spring;
    return _Even(
      from: controller!.value,
      to: forward ? 1 : 0,
      time: forward ? wait + _in : _out,
    );
  }

  @override
  Widget buildModalBarrier() => Stack(
    fit: StackFit.expand,
    children: [
      IgnorePointer(
        child: FadeTransition(
          opacity: _shade,
          child: ColoredBox(color: scrim),
        ),
      ),
      super.buildModalBarrier(),
    ],
  );
}

// The part of a dialog's way that starts after [wait].
class _Share extends Animation<double> with AnimationWithParentMixin<double> {
  _Share(this.route, this.wait, {this.isPage = false, this.stays = false});

  final SpectrumDialogRoute<Object?> route;
  final Duration wait;
  final bool isPage;
  final bool stays;

  @override
  Animation<double> get parent => route.animation!;

  double _in(double way) {
    final now = (route.wait + SpectrumDialogRoute._in) * way - wait;
    return spectrumEase.transform(
      (now.inMicroseconds / SpectrumDialogRoute._in.inMicroseconds).clamp(
        0.0,
        1.0,
      ),
    );
  }

  @override
  double get value {
    final way = parent.value;
    // The route fades all it holds itself then.
    if (route._still) return isPage ? way : 1;
    final turn = route._turn;
    if (turn == null) return _in(way);
    final left = turn == 0 ? 0.0 : spectrumEase.flipped.transform(way / turn);
    final shown = _in(turn);
    return stays ? 1 - (1 - shown) * left : shown * left;
  }
}

// From one place to another at one speed.
class _Even extends Simulation {
  _Even({required this.from, required this.to, required Duration time})
    : _seconds = time.inMicroseconds / Duration.microsecondsPerSecond;

  final double from;
  final double to;
  final double _seconds;

  @override
  double x(double time) =>
      from + (to - from) * (time / _seconds).clamp(0.0, 1.0);

  @override
  double dx(double time) => isDone(time) ? 0 : (to - from) / _seconds;

  @override
  bool isDone(double time) => time >= _seconds;
}

/// [child], which fades in as [animation] runs and moves to its place from
/// [from] away. Not exported.
class SpectrumOpening extends StatefulWidget {
  /// Opens [child].
  const SpectrumOpening({
    super.key,
    required this.animation,
    required this.from,
    this.rise,
    this.settles = false,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// How far from its place it starts.
  final Offset from;

  /// How near its place it is, where that isn't [animation].
  final Animation<double>? rise;

  /// Whether [animation] comes to rest as a spring does, as a popover's does
  /// in ui_core; it is read back as time then, and eased as Spectrum eases.
  final bool settles;

  /// What opens.
  final Widget child;

  @override
  State<SpectrumOpening> createState() => _SpectrumOpeningState();
}

class _SpectrumOpeningState extends State<SpectrumOpening> {
  // The spring's value and what was shown for it, now and where it last
  // turned.
  double _way = 0;
  double _shown = 0;
  double _wayFrom = 0;
  double _shownFrom = 0;
  bool _leaves = false;

  double _eased(double way) {
    if (way == _way) return _shown;
    final leaves = way < _way;
    if (leaves != _leaves) {
      _leaves = leaves;
      _wayFrom = _way;
      _shownFrom = _shown;
    }
    _way = way;
    final to = leaves ? 0.0 : 1.0;
    final done = _wayFrom == to ? 1.0 : (way - _wayFrom) / (to - _wayFrom);
    final curve = leaves ? spectrumEaseIn : Curves.ease;
    final share = curve.transform(_timeOf(done));
    return _shown = _shownFrom + (to - _shownFrom) * share;
  }

  // The share of its time after which a critically damped spring has gone
  // [done] of its way: (1 + x)e^(-x) is left of it at x, and at 9.2334 none
  // that shows.
  static double _timeOf(double done) {
    if (done <= 0) return 0;
    if (done >= 0.999) return 1;
    const rest = 9.2334;
    var low = 0.0, high = rest;
    for (var n = 0; n < 24; n++) {
      final x = (low + high) / 2;
      if (1 - (1 + x) * math.exp(-x) < done) {
        low = x;
      } else {
        high = x;
      }
    }
    return low / rest;
  }

  @override
  Widget build(BuildContext context) {
    final way = widget.animation;
    if (way == null) return widget.child;
    final still = rawReduceMotionOf(context);
    return AnimatedBuilder(
      animation: way,
      child: widget.child,
      builder: (context, child) {
        final shown = widget.settles
            ? _eased(way.value)
            : way.value.clamp(0.0, 1.0);
        final near = widget.rise?.value ?? shown;
        return Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: still ? Offset.zero : widget.from * (1 - near),
            child: child,
          ),
        );
      },
    );
  }
}

/// Where a piece that stands at [info]'s side of what opened it comes from.
Offset spectrumOpensFrom(RawPopoverInfo info, TextDirection direction) =>
    switch (info.side) {
      RawPopoverSide.below => const Offset(0, -4),
      RawPopoverSide.above => const Offset(0, 4),
      RawPopoverSide.start => Offset(
        direction == TextDirection.ltr ? 4 : -4,
        0,
      ),
      RawPopoverSide.end => Offset(direction == TextDirection.ltr ? -4 : 4, 0),
    };

/// The piece a menu or a popover stands on. Not exported.
class SpectrumFloating extends StatelessWidget {
  /// A piece holding [child].
  const SpectrumFloating({
    super.key,
    this.info,
    this.showsArrow = false,
    required this.layers,
    this.padding = EdgeInsets.zero,
    this.clip = false,
    required this.child,
  });

  /// Where it stands; null for one that is always open.
  final RawPopoverInfo? info;

  /// Whether an arrow points at what opened it.
  final bool showsArrow;

  /// Its styles, the first wins.
  final List<SpectrumStyle?> layers;

  /// The room inside it.
  final EdgeInsetsGeometry padding;

  /// Whether [child] reaches its corners, and is cut there.
  final bool clip;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors;
    final at = info;
    final inner = Padding(padding: part.padding(padding), child: child);
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.menu);
    final piece = SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: c.layer2,
          line: c.isDark ? c.gray[200] : null,
          lineOutside: true,
          radius: part.corners.menu,
          elevation: showsArrow
              ? SpectrumElevation.none
              : SpectrumElevation.elevated,
        ),
      ),
      // A press beside its rows is not one outside it.
      child: MetaData(
        behavior: HitTestBehavior.opaque,
        child: clip ? ClipRRect(borderRadius: corners, child: inner) : inner,
      ),
    );
    final words = DefaultTextStyle(
      style: part.text(part.words, part.ink(c.body)),
      child: IconTheme.merge(
        data: IconThemeData(color: part.iconInk(c.body), size: part.line),
        child: piece,
      ),
    );
    if (at == null) return words;
    return SpectrumOpening(
      animation: at.animation,
      settles: true,
      from: spectrumOpensFrom(at, part.direction),
      child: showsArrow
          ? CustomPaint(
              painter: _Arrow(
                at,
                fill: null,
                isDark: c.isDark,
                corners: corners,
                direction: part.direction,
              ),
              foregroundPainter: _Arrow(
                at,
                fill: part.look.backgroundColor ?? c.layer2,
                line: part.look.sideColor ?? (c.isDark ? c.gray[200] : null),
                isDark: c.isDark,
                corners: corners,
                direction: part.direction,
              ),
              child: words,
            )
          : words,
    );
  }
}

// The arrow from a popover's edge to the middle of what opened it: 18 wide and
// 9 high, with a rounded tip. Without a fill it is the shadow under both.
class _Arrow extends CustomPainter {
  _Arrow(
    this.info, {
    required this.fill,
    this.line,
    required this.isDark,
    required this.corners,
    required this.direction,
  }) : super(repaint: info.surfaceRect);

  final RawPopoverInfo info;
  final Color? fill, line;
  final bool isDark;
  final BorderRadius corners;
  final TextDirection direction;

  static final Path _tip = Path()
    ..moveTo(-8, -0.5)
    ..lineTo(-8, 0)
    ..lineTo(-1.062, 7.526)
    ..cubicTo(-0.928, 7.674, -0.764, 7.794, -0.581, 7.875)
    ..cubicTo(-0.398, 7.957, -0.2, 8, 0, 8)
    ..cubicTo(0.2, 7.999, 0.397, 7.956, 0.58, 7.874)
    ..cubicTo(0.762, 7.792, 0.925, 7.673, 1.059, 7.525)
    ..lineTo(8, 0)
    ..lineTo(8, -0.5);

  @override
  void paint(Canvas canvas, Size size) {
    final place = info.surfaceRect.value;
    final target = place == null
        ? size.center(Offset.zero)
        : info.anchorRect.center - place.topLeft;
    const least = 19.0;
    double within(double at, double length) =>
        length < 2 * least ? length / 2 : at.clamp(least, length - least);
    final ltr = direction == TextDirection.ltr;
    final (at, turn) = switch (info.side) {
      RawPopoverSide.above => (
        Offset(within(target.dx, size.width), size.height),
        0.0,
      ),
      RawPopoverSide.below => (
        Offset(within(target.dx, size.width), 0),
        math.pi,
      ),
      RawPopoverSide.start => (
        Offset(ltr ? size.width : 0, within(target.dy, size.height)),
        ltr ? -math.pi / 2 : math.pi / 2,
      ),
      RawPopoverSide.end => (
        Offset(ltr ? 0 : size.width, within(target.dy, size.height)),
        ltr ? math.pi / 2 : -math.pi / 2,
      ),
    };
    canvas
      ..save()
      ..translate(at.dx, at.dy);
    if (fill == null) {
      final shape = Path.combine(
        PathOperation.union,
        _tip.transform(Matrix4.rotationZ(turn).storage),
        Path()..addRRect(corners.toRRect(-at & size)),
      );
      // Twice as soft as a menu's: one shadow of the box and its arrow.
      for (final (y, sigma, alpha) in const [
        (4.0, 12.0, 0.08),
        (2.0, 6.0, 0.04),
        (0.0, 2.0, 0.12),
      ]) {
        canvas.drawPath(
          shape.shift(Offset(0, y)),
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, isDark ? alpha * 3 : alpha)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
        );
      }
      canvas.restore();
      return;
    }
    canvas
      ..rotate(turn)
      ..drawPath(_tip, Paint()..color = fill!);
    if (line case final edge?) {
      canvas.drawPath(
        _tip,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Arrow old) =>
      old.info != info ||
      old.fill != fill ||
      old.line != line ||
      old.isDark != isDark ||
      old.corners != corners ||
      old.direction != direction;
}
