import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'compact.dart';

// How what stands over a page comes and goes. Not exported.

/// A list or a small panel beside what opened it, and a message. It runs evenly;
/// [AntEased] gives it its curves.
const RawMotion antPopoverMotion = RawMotion.timed(
  duration: antMid,
  curve: Curves.linear,
  exact: true,
);

/// A dialog, which goes faster than it comes.
const RawMotion antModalMotion = RawMotion.timed(
  duration: antSlow,
  reverseDuration: antMid,
  curve: Curves.linear,
  exact: true,
);

/// A dialog on a phone, in and out.
const RawMotion antPhoneDialogMotion = RawMotion.spring(
  dampingRatio: 0.807,
  stiffness: 166.7,
);

/// What rises from a phone's foot.
const RawMotion antPopupMotion = RawMotion.spring(
  dampingRatio: 1.37,
  stiffness: 750,
);

/// Builds [child] by how far it is on a curve while [animation] runs evenly: on
/// [curve] as it comes and on [reverseCurve] as it goes, each over its time.
class AntEased extends StatefulWidget {
  /// Builds by [animation].
  const AntEased({
    super.key,
    required this.animation,
    required this.curve,
    Curve? reverseCurve,
    required this.builder,
    this.child,
  }) : reverseCurve = reverseCurve ?? curve;

  /// How much of its time it has had, from 0 to 1.
  final Animation<double> animation;

  /// How it comes.
  final Curve curve;

  /// How it goes.
  final Curve reverseCurve;

  /// Builds [child] at 0, when it is gone, to 1, when it is there.
  final ValueWidgetBuilder<double> builder;

  /// What moves.
  final Widget? child;

  @override
  State<AntEased> createState() => _AntEasedState();
}

class _AntEasedState extends State<AntEased> {
  // Whether it stood open last. One that turns back half way goes back as it
  // came.
  late bool _wasOpen = _value > 0.999;

  double get _value => widget.animation.value.clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.animation,
    child: widget.child,
    builder: (context, child) {
      final value = _value;
      if (value > 0.999) _wasOpen = true;
      if (value < 0.001) _wasOpen = false;
      return widget.builder(
        context,
        _wasOpen
            ? 1 - widget.reverseCurve.transform(1 - value)
            : widget.curve.transform(value),
        child,
      );
    },
  );
}

/// The page behind a dialog while it goes dark, in a fifth of a second.
Widget antModalMask(Color color, Animation<double> animation) => _mask(
  color,
  animation,
  Interval(0, antMid.inMilliseconds / antSlow.inMilliseconds),
  Curves.linear,
);

/// The page behind what comes up on a phone, which moves on [motion]: it goes
/// dark on a spring of its own.
RawBarrierBuilder antPhoneMask(Color color, {required RawMotion motion}) =>
    (context, animation) =>
        _mask(color, animation, _Beside(motion), _Beside(motion));

Widget _mask(
  Color color,
  Animation<double> animation,
  Curve curve,
  Curve reverseCurve,
) => AntEased(
  animation: animation,
  curve: curve,
  reverseCurve: reverseCurve,
  builder: (context, t, _) =>
      ColoredBox(color: color.withValues(alpha: color.a * t)),
);

// How far the dark of a phone's page is when what runs on [motion] has come some
// way: where that is tells how long ago it was let go.
class _Beside extends Curve {
  const _Beside(this.motion);

  final RawMotion motion;

  @override
  double transformInternal(double t) {
    SpringSimulation onItsWay(SpringDescription spring) =>
        SpringSimulation(spring, 0, 1, 0);
    final leading = onItsWay(const RawMotionPolicy().springOf(motion));
    var from = 0.0, to = 1.0;
    // It is there by then, or past it for the first time.
    for (var time = 0.05; time < 1; time += 0.05) {
      if (leading.x(time) >= t) {
        to = time;
        break;
      }
    }
    for (var i = 0; i < 16; i++) {
      final middle = (from + to) / 2;
      leading.x(middle) < t ? from = middle : to = middle;
    }
    return onItsWay(rawSpring(dampingRatio: 0.949, stiffness: 250))
        .x(to)
        .clamp(0.0, 1.0);
  }
}

/// [child], which unrolls from the side of what opened it as it fades in, or
/// grows from its corner where it stands beside it. Not exported.
class AntUnrolling extends StatelessWidget {
  /// Opens [child] at [info].
  AntUnrolling({super.key, required RawPopoverInfo info, required this.child})
    : animation = info.animation,
      side = info.side;

  /// Opens [child], which stands on [side] of what it belongs to.
  const AntUnrolling.from({
    super.key,
    required this.animation,
    required this.side,
    required this.child,
  });

  /// How far it is open.
  final Animation<double> animation;

  /// The side it stands on.
  final RawPopoverSide side;

  /// What opens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final (beside, from) = switch (side) {
      RawPopoverSide.below => (false, Alignment.topCenter),
      RawPopoverSide.above => (false, Alignment.bottomCenter),
      RawPopoverSide.end => (
        true,
        ltr ? Alignment.topLeft : Alignment.topRight,
      ),
      RawPopoverSide.start => (
        true,
        ltr ? Alignment.topRight : Alignment.topLeft,
      ),
    };
    return AntEased(
      animation: animation,
      curve: antEaseOutQuint,
      reverseCurve: antEaseInQuint,
      builder: (context, t, child) {
        final scale = still ? 1.0 : 0.8 + 0.2 * t;
        return Opacity(
          opacity: t,
          child: Transform.scale(
            scaleX: beside ? scale : 1,
            scaleY: scale,
            alignment: from,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// The side of a control on which a tooltip or a popover stands; it takes the
/// other side where there is no room.
///
/// {@category Overlays}
enum AntPlacement {
  /// Over it.
  top(RawPopoverSide.above),

  /// Over it, from its start on.
  topStart(RawPopoverSide.above, RawPopoverAlign.start),

  /// Over it, up to its end.
  topEnd(RawPopoverSide.above, RawPopoverAlign.end),

  /// Under it.
  bottom(RawPopoverSide.below),

  /// Under it, from its start on.
  bottomStart(RawPopoverSide.below, RawPopoverAlign.start),

  /// Under it, up to its end.
  bottomEnd(RawPopoverSide.below, RawPopoverAlign.end),

  /// Before it in the reading direction.
  start(RawPopoverSide.start),

  /// Before it, from its top on.
  startTop(RawPopoverSide.start, RawPopoverAlign.start),

  /// Before it, down to its foot.
  startBottom(RawPopoverSide.start, RawPopoverAlign.end),

  /// After it in the reading direction.
  end(RawPopoverSide.end),

  /// After it, from its top on.
  endTop(RawPopoverSide.end, RawPopoverAlign.start),

  /// After it, down to its foot.
  endBottom(RawPopoverSide.end, RawPopoverAlign.end);

  const AntPlacement(this._side, [this._align = RawPopoverAlign.center]);

  final RawPopoverSide _side;
  final RawPopoverAlign _align;
}

/// The side [placement] means. Not exported.
RawPopoverSide antSideOf(AntPlacement placement) => placement._side;

/// How [placement] lines up with the control. Not exported.
RawPopoverAlign antAlignOf(AntPlacement placement) => placement._align;

/// [child], which grows to its size out of the point it stands at, as it fades
/// in: what has an arrow. Not exported.
class AntGrowing extends StatelessWidget {
  /// Opens [child], which stands at [side] of a control and points at [tip], a
  /// place in it.
  const AntGrowing({
    super.key,
    required this.animation,
    required this.side,
    this.tip,
    required this.child,
  });

  /// How much of its time it has had.
  final Animation<double> animation;

  /// Where it stands.
  final RawPopoverSide side;

  /// Where its arrow is; the middle of its edge when null.
  final Offset Function()? tip;

  /// What opens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return AntEased(
      animation: animation,
      curve: antEaseOutCirc,
      reverseCurve: antEaseInOutCirc,
      builder: (context, t, child) {
        final scale = still ? 1.0 : 0.8 + 0.2 * t;
        return Opacity(
          opacity: t,
          child: tip == null
              ? Transform.scale(
                  scale: scale,
                  alignment: switch (side) {
                    RawPopoverSide.above => Alignment.bottomCenter,
                    RawPopoverSide.below => Alignment.topCenter,
                    RawPopoverSide.start =>
                      ltr ? Alignment.centerRight : Alignment.centerLeft,
                    RawPopoverSide.end =>
                      ltr ? Alignment.centerLeft : Alignment.centerRight,
                  },
                  child: child,
                )
              : Transform.scale(
                  scale: scale,
                  alignment: Alignment.topLeft,
                  origin: tip!(),
                  child: child,
                ),
        );
      },
      child: child,
    );
  }
}

/// The small arrow from the edge of a piece to what it is about: 16 wide, with
/// a rounded tip. Not exported.
class AntArrow extends CustomPainter {
  /// In [color], at [side] of the control; [at] says where along the piece.
  AntArrow({
    required this.side,
    required this.color,
    required this.leftToRight,
    this.at,
    super.repaint,
  });

  /// Where the piece stands.
  final RawPopoverSide side;

  /// Its colour.
  final Color color;

  /// The reading direction.
  final bool leftToRight;

  /// The middle of what it points at, in the piece's own place; its middle when
  /// null.
  final Offset? Function()? at;

  // The tip up, its foot on 0.
  static final Path _tip = Path()
    ..moveTo(-8, 0.5)
    ..lineTo(-8, 0)
    ..arcToPoint(
      const Offset(-5.172, -1.172),
      radius: const Radius.circular(4),
      clockwise: false,
    )
    ..lineTo(-1.414, -4.929)
    ..arcToPoint(const Offset(1.414, -4.929), radius: const Radius.circular(2))
    ..lineTo(5.172, -1.172)
    ..arcToPoint(
      const Offset(8, 0),
      radius: const Radius.circular(4),
      clockwise: false,
    )
    ..lineTo(8, 0.5)
    ..close();

  /// Where the arrow of a piece of [size] stands: 12 from a corner at least.
  static Offset placeIn(
    Size size,
    RawPopoverSide side, {
    required bool leftToRight,
    Offset? at,
  }) {
    const least = 20.0;
    double within(double? at, double length) => at == null || length < 2 * least
        ? length / 2
        : at.clamp(least, length - least);
    return switch (side) {
      RawPopoverSide.above => Offset(within(at?.dx, size.width), size.height),
      RawPopoverSide.below => Offset(within(at?.dx, size.width), 0),
      RawPopoverSide.start => Offset(
        leftToRight ? size.width : 0,
        within(at?.dy, size.height),
      ),
      RawPopoverSide.end => Offset(
        leftToRight ? 0 : size.width,
        within(at?.dy, size.height),
      ),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final place = placeIn(size, side, leftToRight: leftToRight, at: at?.call());
    canvas
      ..save()
      ..translate(place.dx, place.dy)
      ..rotate(switch (side) {
        RawPopoverSide.below => 0,
        RawPopoverSide.above => math.pi,
        RawPopoverSide.start => leftToRight ? math.pi / 2 : -math.pi / 2,
        RawPopoverSide.end => leftToRight ? -math.pi / 2 : math.pi / 2,
      })
      ..drawPath(_tip, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(AntArrow old) =>
      old.side != side || old.color != color || old.leftToRight != leftToRight;
}

/// The piece a list or a small panel stands on. Not exported.
class AntFloating extends StatelessWidget {
  /// A piece holding [child].
  const AntFloating({
    super.key,
    this.info,
    required this.layers,
    this.padding = EdgeInsets.zero,
    this.fill,
    this.arrow = false,
    this.pointer,
    this.elevation = AntElevation.floating,
    required this.child,
  });

  /// Where it stands; null for one that is always open.
  final RawPopoverInfo? info;

  /// Its styles, the first wins.
  final List<AntStyle?> layers;

  /// The room inside it.
  final EdgeInsetsGeometry padding;

  /// Its colour; the theme's for what stands over a page when null.
  final Color? fill;

  /// Whether an arrow points at what opened it.
  final bool arrow;

  /// How far from its start an arrow stands on a piece that unrolls.
  final double? pointer;

  /// How far off the page it is.
  final AntElevation elevation;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final at = info;
    final face = AntFace(
      fill: fill ?? c.elevated,
      radius: part.corners.lg,
      shadows: elevation.shadows(isDark: c.isDark),
    );
    final piece = DefaultTextStyle(
      style: part.text(part.type.base, part.ink(c.text)),
      child: IconTheme.merge(
        data: IconThemeData(color: part.iconInk(c.text)),
        child: part.surface(
          face,
          child: ClipRRect(
            borderRadius: part.cornersOf(face),
            child: Padding(
              padding: part.padding(padding),
              child: AntJoint(start: true, end: true, child: child),
            ),
          ),
        ),
      ),
    );
    if (at == null) return piece;
    final ltr = part.direction == TextDirection.ltr;
    if (!arrow) {
      final from = pointer;
      return AntUnrolling(
        info: at,
        child: from == null
            ? piece
            : CustomPaint(
                foregroundPainter: AntArrow(
                  side: at.side,
                  color: part.look.backgroundColor ?? face.fill,
                  leftToRight: ltr,
                  at: () => Offset(
                    ltr ? from : (at.surfaceRect.value?.width ?? from) - from,
                    0,
                  ),
                  repaint: at.surfaceRect,
                ),
                child: piece,
              ),
      );
    }
    Offset? middle() {
      final place = at.surfaceRect.value;
      return place == null ? null : at.anchorRect.center - place.topLeft;
    }

    return AntGrowing(
      animation: at.animation,
      side: at.side,
      tip: () {
        final size = at.surfaceRect.value?.size ?? Size.zero;
        return AntArrow.placeIn(size, at.side, leftToRight: ltr, at: middle());
      },
      child: CustomPaint(
        foregroundPainter: AntArrow(
          side: at.side,
          color: part.look.backgroundColor ?? face.fill,
          leftToRight: ltr,
          at: () => middle() ?? Offset.zero,
          repaint: at.surfaceRect,
        ),
        child: piece,
      ),
    );
  }
}

/// [child] in the theme of [context], for a route that stands over the page:
/// it looks as the page it was opened from does.
Widget antThemed(AntThemeData theme, Widget child) =>
    AntTheme(data: theme, child: child);

/// [child] while it opens and closes in height: what a row unrolls under
/// itself. Not exported.
class AntUnfold extends StatefulWidget {
  /// Shows [child] while it is [open].
  const AntUnfold({super.key, required this.open, required this.child});

  /// Whether it shows.
  final bool open;

  /// What is in it.
  final Widget child;

  @override
  State<AntUnfold> createState() => _AntUnfoldState();
}

class _AntUnfoldState extends State<AntUnfold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _way = AnimationController(
    vsync: this,
    duration: antMid,
    value: widget.open ? 1 : 0,
  );

  @override
  void didUpdateWidget(AntUnfold old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    if (rawReduceMotionOf(context)) {
      _way.value = widget.open ? 1 : 0;
    } else {
      widget.open ? _way.forward() : _way.reverse();
    }
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _way,
    child: widget.child,
    builder: (context, child) {
      if (_way.isDismissed) return const SizedBox(width: double.infinity);
      if (_way.isCompleted) return child!;
      final t = antEaseInOut.transform(_way.value);
      return ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: t,
          child: Opacity(opacity: t, child: child),
        ),
      );
    },
  );
}
