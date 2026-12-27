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
  curve: spectrumEaseOut,
  reverseCurve: spectrumEaseIn,
);

/// A dialog: up from 20 lower, after the page has begun to darken.
const RawMotion spectrumDialogMotion = RawMotion.timed(
  duration: Duration(milliseconds: 410),
  reverseDuration: Duration(milliseconds: 130),
  curve: Curves.linear,
);

/// A dialog's way out.
const RawMotion spectrumDialogExit = RawMotion.timed(
  duration: Duration(milliseconds: 130),
);

/// [child], which fades in as [animation] runs and moves to its place from
/// [from] away. Not exported.
class SpectrumOpening extends StatelessWidget {
  /// Opens [child].
  const SpectrumOpening({
    super.key,
    required this.animation,
    required this.from,
    this.wait = 0,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// How far from its place it starts.
  final Offset from;

  /// The share of the way in that passes before it starts.
  final double wait;

  /// What opens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final way = animation;
    if (way == null) return child;
    double at() {
      final value = way.value.clamp(0.0, 1.0);
      if (wait == 0 || way.status == AnimationStatus.reverse) return value;
      return ((value - wait) / (1 - wait)).clamp(0.0, 1.0);
    }

    final still = rawReduceMotionOf(context);
    return AnimatedBuilder(
      animation: way,
      child: child,
      builder: (context, child) {
        final t = at();
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: still ? Offset.zero : from * (1 - t),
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
          ..style = PaintingStyle.stroke,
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
