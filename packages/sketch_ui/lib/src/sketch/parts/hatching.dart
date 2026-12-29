/// Hatching that a hand lays stroke by stroke: what fills behind a knob that is
/// pushed, and a key that is held.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../effects.dart';
import '../pencil.dart';
import '../theme.dart';
import 'styled.dart';

/// Hatching in [color] inside the outline of [decoration], as far as [share] of
/// the box from its start: whole strokes, and the last one as long as it has got.
class SketchHatching extends StatelessWidget {
  /// Hatching over [share] of its box, under [child].
  const SketchHatching({
    super.key,
    required this.decoration,
    required this.color,
    required this.share,
    required this.seed,
    this.end,
    this.child,
  });

  /// What it stays inside: the frame round it.
  final SketchDecoration decoration;

  /// The strokes' colour.
  final Color color;

  /// How much is hatched: 0 none, 1 all of it. The strokes lean, so between the
  /// two their edge leans as well.
  final double share;

  /// The seed the strokes are drawn from.
  final int seed;

  /// How far from the box's start the strokes reach, whatever [share] says: to a
  /// half round there, about a knob as high as the box; null: to its end.
  final double? end;

  /// What stands on it.
  final Widget? child;

  /// The share at which the strokes' edge crosses the middle of a box `size` at
  /// `x` from its start.
  static double shareAt(double x, Size size) =>
      (x + size.height / 2) / (size.width + size.height);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180),
    child: child,
    builder: (context, color, child) => CustomPaint(
      painter: _Hatching(
        decoration: decoration,
        color: color ?? this.color,
        share: share.clamp(0.0, 1.0),
        seed: seed,
        end: end,
        effects: SketchTheme.of(context).effects,
        direction: Directionality.of(context),
      ),
      child: child,
    ),
  );
}

class _Hatching extends CustomPainter {
  const _Hatching({
    required this.decoration,
    required this.color,
    required this.share,
    required this.seed,
    required this.end,
    required this.effects,
    required this.direction,
  });

  final SketchDecoration decoration;
  final Color color;
  final double share;
  final int seed;
  final double? end;
  final SketchEffects effects;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (share <= 0 || size.isEmpty) return;
    final rect = Offset.zero & size;
    final inset = decoration.stroke / 2 + 0.6;
    canvas
      ..save()
      ..clipPath(
        sketchDecorationOutline(
          sketchNested(decoration, inset, direction),
          rect.deflate(inset),
          direction,
        ),
      );
    if (end case final end?) {
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          direction == TextDirection.rtl
              ? Rect.fromLTRB(size.width - end, 0, size.width, size.height)
              : Rect.fromLTRB(0, 0, end, size.height),
          Radius.circular(size.height / 2),
        ),
      );
    }
    final hatch = effects.hatch;
    if (hatch.pattern == SketchHatchPattern.solid) {
      final wide = (size.width + size.height) * share - size.height / 2;
      canvas.drawRect(
        direction == TextDirection.rtl
            ? Rect.fromLTRB(size.width - wide, 0, size.width, size.height)
            : Rect.fromLTRB(0, 0, wide, size.height),
        Paint()
          ..color = color.withValues(
            alpha: color.a * SketchDecorationPainter.flatShare,
          ),
      );
    } else {
      if (share < 1) canvas.clipPath(_laid(size, _gap * hatch.spacing));
      hatch.paint(
        canvas,
        rect,
        seed: seed ^ 0x5bd1e995,
        gap: _gap,
        width: 1.2,
        color: color,
      );
    }
    canvas.restore();
  }

  static const double _gap = 4;

  // Where the strokes laid so far run: up to a line as steep as they are, and
  // one stroke more from its foot (from its head in a right-to-left page).
  Path _laid(Size size, double gap) {
    final high = size.height;
    final wide = size.width + high;
    final strokes = wide * share / gap;
    final whole = strokes.floorToDouble();
    final part = (strokes - whole) * high;
    final path = Path();
    if (direction == TextDirection.rtl) {
      final x = wide - whole * gap - high;
      return path
        ..moveTo(x, high)
        ..lineTo(x + high - part, part)
        ..lineTo(x + high - part - gap, part)
        ..lineTo(x + high - gap, 0)
        ..lineTo(wide + high, 0)
        ..lineTo(wide + high, high)
        ..close();
    }
    final x = whole * gap - high;
    return path
      ..moveTo(-high, high)
      ..lineTo(x + gap, high)
      ..lineTo(x + gap + part, high - part)
      ..lineTo(x + part, high - part)
      ..lineTo(x + high, 0)
      ..lineTo(-high, 0)
      ..close();
  }

  @override
  bool shouldRepaint(_Hatching old) =>
      old.decoration != decoration ||
      old.color != color ||
      old.share != share ||
      old.seed != seed ||
      old.end != end ||
      old.effects != effects ||
      old.direction != direction;
}

/// The paper a hand leaves round words that stand on hatching: its strokes stop
/// short of them, one a little sooner than the next.
class SketchSpared extends StatelessWidget {
  /// Paper round [child]; nothing at all while it is not [shown].
  const SketchSpared({
    super.key,
    required this.color,
    required this.seed,
    this.shown = true,
    required this.child,
  });

  /// The paper's colour.
  final Color color;

  /// The seed its edge is drawn from.
  final int seed;

  /// Whether there is hatching to keep out.
  final bool shown;

  /// The words, with their glyph.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: shown ? _Spared(color, seed) : null, child: child);
}

class _Spared extends CustomPainter {
  const _Spared(this.color, this.seed);

  final Color color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final box = Rect.fromLTRB(-9, -2, size.width + 9, size.height + 2);
    final round = RRect.fromRectAndRadius(
      box,
      Radius.circular(math.min(16, box.height / 2)),
    );
    final edge = (Path()..addRRect(round)).computeMetrics().first;
    final random = math.Random(seed ^ 0x2f6e2b1);
    final steps = math.max(12, (edge.length / 4).round());
    canvas.drawPath(
      Path()..addPolygon([
        for (var i = 0; i < steps; i++)
          if (edge.getTangentForOffset(edge.length * i / steps) case final at?)
            at.position +
                Offset(at.vector.dy, -at.vector.dx) *
                    (random.nextDouble() * 2.4 - 0.8),
      ], true),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Spared old) => old.color != color || old.seed != seed;
}
