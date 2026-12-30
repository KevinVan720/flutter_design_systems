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

/// The motion of a menu, a popover and a message.
const RawMotion antPopoverMotion = RawMotion.timed(
  duration: antMid,
  curve: Curves.linear,
  exact: true,
);

/// The motion of a window on a desktop, which closes faster than it opens.
const RawMotion antModalMotion = RawMotion.timed(
  duration: antSlow,
  reverseDuration: antMid,
  curve: Curves.linear,
  exact: true,
);

/// The motion of a window on a phone.
const RawMotion antPhoneDialogMotion = RawMotion.spring(
  dampingRatio: 0.807,
  stiffness: 166.7,
);

/// The motion of a sheet at the bottom of a phone.
const RawMotion antPopupMotion = RawMotion.spring(
  dampingRatio: 1.37,
  stiffness: 750,
);

/// Applies curves to [animation]: [curve] while something opens and
/// [reverseCurve] while it closes.
class AntEased extends StatefulWidget {
  /// Builds with [animation].
  const AntEased({
    super.key,
    required this.animation,
    required this.curve,
    Curve? reverseCurve,
    required this.builder,
    this.child,
  }) : reverseCurve = reverseCurve ?? curve;

  /// The animation, from 0 to 1.
  final Animation<double> animation;

  /// The curve while it opens.
  final Curve curve;

  /// The curve while it closes.
  final Curve reverseCurve;

  /// Builds [child] for a value from 0, when it is gone, to 1, when it is
  /// there.
  final ValueWidgetBuilder<double> builder;

  /// The widget that is animated.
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

/// The layer over the page behind a window on a desktop.
Widget antModalMask(Color color, Animation<double> animation) => _mask(
  color,
  animation,
  Interval(0, antMid.inMilliseconds / antSlow.inMilliseconds),
  Curves.linear,
);

/// The layer over the page behind a window or a sheet on a phone that moves
/// with [motion].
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

/// [child], which unfolds from its button while it fades in.
class AntUnrolling extends StatelessWidget {
  /// Opens [child] at the place in [info].
  AntUnrolling({super.key, required RawPopoverInfo info, required this.child})
    : animation = info.animation,
      side = info.side;

  /// Opens [child], which is at [side] of its button.
  const AntUnrolling.from({
    super.key,
    required this.animation,
    required this.side,
    required this.child,
  });

  /// The animation that opens it.
  final Animation<double> animation;

  /// The side of the button it is at.
  final RawPopoverSide side;

  /// The widget that appears.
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

/// The side of a control where a tooltip or a popover is. Without space there
/// it is on the other side.
///
/// {@category Overlays}
enum AntPlacement {
  /// Above it.
  top(RawPopoverSide.above),

  /// Above it, at its start.
  topStart(RawPopoverSide.above, RawPopoverAlign.start),

  /// Above it, at its end.
  topEnd(RawPopoverSide.above, RawPopoverAlign.end),

  /// Below it.
  bottom(RawPopoverSide.below),

  /// Below it, at its start.
  bottomStart(RawPopoverSide.below, RawPopoverAlign.start),

  /// Below it, at its end.
  bottomEnd(RawPopoverSide.below, RawPopoverAlign.end),

  /// Before it.
  start(RawPopoverSide.start),

  /// Before it, at its top.
  startTop(RawPopoverSide.start, RawPopoverAlign.start),

  /// Before it, at its bottom.
  startBottom(RawPopoverSide.start, RawPopoverAlign.end),

  /// After it.
  end(RawPopoverSide.end),

  /// After it, at its top.
  endTop(RawPopoverSide.end, RawPopoverAlign.start),

  /// After it, at its bottom.
  endBottom(RawPopoverSide.end, RawPopoverAlign.end);

  const AntPlacement(this._side, [this._align = RawPopoverAlign.center]);

  final RawPopoverSide _side;
  final RawPopoverAlign _align;
}

/// The side of the control that [placement] stands for.
RawPopoverSide antSideOf(AntPlacement placement) => placement._side;

/// Where [placement] is along the control.
RawPopoverAlign antAlignOf(AntPlacement placement) => placement._align;

/// [child], which grows from its arrow while it fades in.
class AntGrowing extends StatelessWidget {
  /// Opens [child], which is at [side] of a control.
  const AntGrowing({
    super.key,
    required this.animation,
    required this.side,
    this.tip,
    required this.child,
  });

  /// The animation that opens it.
  final Animation<double> animation;

  /// The side of the control it is at.
  final RawPopoverSide side;

  /// Where the tip of its arrow is; the middle of its edge when null.
  final Offset Function()? tip;

  /// The widget that appears.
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

/// The arrow from a popover to its control.
class AntArrow extends CustomPainter {
  /// An arrow in [color].
  AntArrow({
    required this.side,
    required this.color,
    required this.leftToRight,
    this.at,
    super.repaint,
  });

  /// The side of the control where the popover is.
  final RawPopoverSide side;

  /// The colour.
  final Color color;

  /// The reading direction.
  final bool leftToRight;

  /// The point it shows to, from the corner of the popover; the middle of its
  /// edge when null.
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

  /// Where the arrow is on a popover of [size], never close to a corner.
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

/// The background of a menu or a popover.
class AntFloating extends StatelessWidget {
  /// A background for [child].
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

  /// Where it is; null for one that doesn't open and close.
  final RawPopoverInfo? info;

  /// The styles; the first one wins.
  final List<AntStyle?> layers;

  /// The space inside.
  final EdgeInsetsGeometry padding;

  /// The background colour; [AntColors.elevated] when null.
  final Color? fill;

  /// Whether it has an arrow to its button.
  final bool arrow;

  /// How far from the start the arrow is on one without [arrow]; null for none.
  final double? pointer;

  /// The shadow.
  final AntElevation elevation;

  /// The content.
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
          child: RawClipRRect(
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

/// [child] with [theme], for a route over the page.
Widget antThemed(AntThemeData theme, Widget child) =>
    AntTheme(data: theme, child: child);

/// [child], which opens and closes in height, such as the items of a submenu.
class AntUnfold extends StatefulWidget {
  /// Shows [child] while it is [open].
  const AntUnfold({super.key, required this.open, required this.child});

  /// Whether it is open.
  final bool open;

  /// The content.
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
