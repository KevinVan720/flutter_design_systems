import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';

/// Where a piece of work stands: what a [SpectrumWorkMark] shows.
///
/// {@category Feedback}
typedef SpectrumWorkState = RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step
/// of a plan. A plain ring waits; at work a blue arc runs round it; two bars in
/// it are a pause, a check is done, a cross in a red ring is failed, and a full
/// disc with a question mark needs its reader.
///
/// When [state] changes one sign is drawn as the other goes. Under Reduce
/// Motion nothing turns and the states fade into each other.
///
/// A screen reader hears the state in words, or [semanticLabel]; beside words
/// that say it already, give an empty one and the mark is silent.
///
/// ```dart
/// const SpectrumWorkMark(state: SpectrumWorkState.working)
/// ```
///
/// {@category Feedback}
class SpectrumWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const SpectrumWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Where the work stands.
  final SpectrumWorkState state;

  /// Its side, at the reader's normal text size; it grows with the text.
  final double size;

  /// What a screen reader hears; null: the state in words; empty: nothing.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.workMarkStyle]:
  /// [RawStyle.backgroundColor] the arc and the full disc,
  /// [RawStyle.foregroundColor] the ring and the sign in it.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).workMarkStyle,
    ], const {});
    final c = part.colors;
    final side = MediaQuery.textScalerOf(context).scale(size);
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: part.look.motion ?? spectrumChangeMotion,
      turnTime: const Duration(seconds: 1),
      builder: (context, details) => CustomPaint(
        size: Size.square(side),
        painter: _SignPainter(
          details,
          rest: c.gray[state == RawWorkState.working ? 300 : 500],
          run: part.look.backgroundColor ?? c.accent[900],
          ink: part.ink(c.subdued),
          onDisc: const Color(0xFFFFFFFF),
          danger: c.negative[900],
          letter: spectrumWeight(part.type.ui.m, 700),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<RawWorkState>('state', state))
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// A stroke, as a share of the mark's side.
const double _line = 0.08;

// The sign of each state, as far as it is there.
class _SignPainter extends CustomPainter {
  _SignPainter(
    this.details, {
    required this.rest,
    required this.run,
    required this.ink,
    required this.onDisc,
    required this.danger,
    required this.letter,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  // The ring that waits, the arc and the full disc, and the signs.
  final Color rest;
  final Color run;
  final Color ink;
  final Color onDisc;
  final Color danger;
  final TextStyle letter;

  // The new sign begins when the old one has all but gone.
  double _share(RawWorkState state) =>
      ((details.shareOf(state) - 0.35) / 0.65).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    Offset at(double x, double y) => Offset(s * x, s * y);
    Paint pen(Color color, double share) => Paint()
      ..color = color.withValues(alpha: color.a * math.min(1, share * 2))
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * _line
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // One ring in the colour of the state, whole but for the full disc.
    final ring = Rect.fromCircle(
      center: at(0.5, 0.5),
      radius: s * (0.45 - _line / 2),
    );
    final failed = _share(RawWorkState.failed);
    final done = _share(RawWorkState.done);
    final needs = _share(RawWorkState.needsYou);
    canvas.drawOval(
      ring,
      pen(
        Color.lerp(
          Color.lerp(rest, ink, done)!,
          Color.lerp(danger, run, needs),
          math.max(failed, needs),
        )!,
        1,
      ),
    );
    final working = _share(RawWorkState.working);
    if (working > 0) {
      final t = details.turn;
      final (a, b, share) = t < 0.3
          ? (0.25, 0.8, t / 0.3)
          : (0.8, 0.25, (t - 0.3) / 0.7);
      final long =
          a + (b - a) * const Cubic(0.25, 0.1, 0.25, 1.3).transform(share);
      canvas.drawArc(
        ring,
        (const Cubic(0.6, 0.1, 0.3, 0.9).transform(t) - 0.25) * 2 * math.pi,
        long * 2 * math.pi,
        false,
        pen(run, working),
      );
    }
    final paused = _share(RawWorkState.paused);
    if (paused > 0) {
      for (final x in const [0.4, 0.6]) {
        canvas.drawLine(
          at(x, 0.5 - 0.16 * paused),
          at(x, 0.5 + 0.16 * paused),
          pen(ink, paused),
        );
      }
    }
    if (done > 0) {
      _draw(
        canvas,
        Path()
          ..moveTo(s * 0.31, s * 0.52)
          ..lineTo(s * 0.445, s * 0.65)
          ..lineTo(s * 0.69, s * 0.37),
        done,
        pen(ink, done),
      );
    }
    if (failed > 0) {
      _draw(
        canvas,
        Path()
          ..moveTo(s * 0.38, s * 0.38)
          ..lineTo(s * 0.62, s * 0.62)
          ..moveTo(s * 0.62, s * 0.38)
          ..lineTo(s * 0.38, s * 0.62),
        failed,
        pen(danger, failed),
      );
    }
    if (needs > 0) {
      canvas.drawCircle(
        at(0.5, 0.5),
        s * 0.45 * needs,
        Paint()..color = run.withValues(alpha: run.a * needs),
      );
      final sign = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: letter.copyWith(
            fontSize: s * 0.62,
            height: 1,
            color: onDisc.withValues(alpha: onDisc.a * needs),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      sign
        ..paint(canvas, Offset(s - sign.width, s - sign.height) / 2)
        ..dispose();
    }
    canvas.restore();
  }

  static void _draw(Canvas canvas, Path path, double share, Paint pen) {
    for (final line in path.computeMetrics()) {
      canvas.drawPath(line.extractPath(0, line.length * share), pen);
    }
  }

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.details != details ||
      old.rest != rest ||
      old.run != run ||
      old.ink != ink ||
      old.onDisc != onDisc ||
      old.danger != danger ||
      old.letter != letter;
}
