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
  curve: Curves.ease,
  reverseCurve: FlippedCurve(spectrumEaseIn),
  exact: true,
);

/// What a dialog comes in over a page on: the page darkens in a quarter of a
/// second, and the dialog follows 160 ms later in as long, 20 lower at first.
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
    this.waits = true,
  }) : super(
         // One clock for the page and the dialog, at one speed: each takes its
         // own part of it ([_Share]).
         motion: RawMotion.timed(
           duration: Duration(milliseconds: waits ? 410 : 250),
           curve: Curves.linear,
           exact: true,
         ),
         closeMotion: const RawMotion.timed(
           duration: Duration(milliseconds: 130),
           curve: Curves.linear,
           exact: true,
         ),
       );

  /// Whether the dialog waits for the page to be nearly dark; false, both start
  /// together.
  final bool waits;

  // When the dialog starts, and how long each of the two takes, of the way.
  late final double _wait = waits ? 160 / 410 : 0;
  late final double _in = waits ? 250 / 410 : 1;

  /// The colour the page darkens with.
  final Color scrim;

  // Whether it only fades.
  bool _still = false;

  // How far it had come when it was closed.
  double? _turn;

  late final Animation<double> _shade = _Share(this, 0, isPage: true);

  /// How much of the dialog shows.
  late final Animation<double> fade = _Share(this, _wait);

  /// How near the dialog is to its place, where it stays as it leaves.
  late final Animation<double> rise = _Share(this, _wait, stays: true);

  @override
  Color? get barrierColor => null;

  @override
  Simulation createSimulation({required bool forward}) {
    _still = rawReduceMotionOf(navigator!.context);
    _turn = forward ? null : controller!.value;
    return super.createSimulation(forward: forward);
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

// The part of a dialog's way that starts after [wait] of it.
class _Share extends Animation<double> with AnimationWithParentMixin<double> {
  _Share(this.route, this.wait, {this.isPage = false, this.stays = false});

  final SpectrumDialogRoute<Object?> route;
  final double wait;
  final bool isPage;
  final bool stays;

  @override
  Animation<double> get parent => route.animation!;

  double _in(double way) =>
      spectrumEase.transform(((way - wait) / route._in).clamp(0.0, 1.0));

  @override
  double get value {
    final way = parent.value;
    // The route fades all it holds itself then.
    if (route._still) return isPage ? way : 1;
    final turn = route._turn;
    if (turn == null) return _in(way);
    final left = turn == 0
        ? 0.0
        : spectrumEase.flipped.transform(math.min(way / turn, 1));
    final shown = _in(turn);
    return stays ? 1 - (1 - shown) * left : shown * left;
  }
}

/// [child], which fades in as [animation] runs and moves to its place from
/// [from] away. Not exported.
class SpectrumOpening extends StatelessWidget {
  /// Opens [child].
  const SpectrumOpening({
    super.key,
    required this.animation,
    required this.from,
    this.rise,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// How far from its place it starts.
  final Offset from;

  /// How near its place it is, where that isn't [animation].
  final Animation<double>? rise;

  /// What opens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final way = animation;
    if (way == null) return child;
    final still = rawReduceMotionOf(context);
    return AnimatedBuilder(
      animation: way,
      child: child,
      builder: (context, child) {
        final shown = way.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: still ? Offset.zero : from * (1 - (rise?.value ?? shown)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Where a piece that stands at [info]'s side of what opened it comes from.
Offset spectrumOpensFrom(RawPopoverInfo info, TextDirection direction) =>
    spectrumOpensAt(info.side, direction);

/// The way what stands on [side] comes in. Not exported.
Offset spectrumOpensAt(RawPopoverSide side, TextDirection direction) =>
    switch (side) {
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
