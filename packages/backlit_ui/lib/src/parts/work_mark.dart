import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';

/// Where a piece of work stands.
///
/// {@category Feedback}
typedef BacklitWorkState = RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step
/// of a plan. An empty ring waits; at work it has a dot, and the light runs
/// round its edge; two bars in it are a pause, a check is done, a cross in a
/// red ring is failed, and a full disc with a question mark needs its reader.
///
/// When [state] changes one sign is drawn as the other goes. Under Reduce
/// Motion nothing turns and the states fade into each other.
///
/// A screen reader hears the state in words, or [semanticLabel]; beside words
/// that say it already, give an empty one and the mark is silent.
///
/// ```dart
/// const BacklitWorkMark(state: BacklitWorkState.working)
/// ```
///
/// {@category Feedback}
class BacklitWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const BacklitWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Where the work stands.
  final BacklitWorkState state;

  /// Its side, at the reader's normal text size; it grows with the text.
  final double size;

  /// What a screen reader hears; null: the state in words; empty: nothing.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.workMarkStyle]:
  /// [RawStyle.backgroundColor] the round piece,
  /// [RawStyle.foregroundColor] the sign on it, and its light
  /// ([RawStyle.slots]).
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).workMarkStyle,
    ], const {});
    final c = part.colors;
    final side = MediaQuery.textScalerOf(context).scale(size);
    final face = switch (state) {
      RawWorkState.waiting || RawWorkState.paused => BacklitFace.opening(
        fill: c.open,
        radius: side / 2,
        touch: 0,
        rim: c.rim,
      ),
      RawWorkState.needsYou => BacklitFace(
        fill: c.ink,
        radius: side / 2,
        touch: 0,
      ),
      // What works has a lamp behind it, and its light goes round.
      _ => BacklitFace(
        fill: c.raised,
        radius: side / 2,
        gap: math.max(3, side * 0.2),
        touch: 0,
        edge: state == RawWorkState.failed ? c.danger : null,
      ),
    };
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: part.look.motion ?? backlitChangeMotion,
      builder: (context, details) => part.surface(
        state == RawWorkState.needsYou
            ? face.copyWith(fill: part.look.foregroundColor)
            : face,
        busy: state == RawWorkState.working,
        child: CustomPaint(
          size: Size.square(side),
          painter: _SignPainter(
            details,
            ink: part.ink(c.ink),
            quiet: part.ink(c.inkMuted),
            onDisc: part.look.backgroundColor ?? c.wall,
            danger: c.danger,
            letter: part.theme.textTheme.bodyStrong,
          ),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// The sign of each state, as far as it is there.
class _SignPainter extends CustomPainter {
  _SignPainter(
    this.details, {
    required this.ink,
    required this.quiet,
    required this.onDisc,
    required this.danger,
    required this.letter,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ink;
  final Color quiet;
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
      ..strokeWidth = s * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final working = _share(RawWorkState.working);
    if (working > 0) {
      canvas.drawCircle(
        at(0.5, 0.5),
        s * 0.15 * working,
        Paint()..color = ink.withValues(alpha: ink.a * working),
      );
    }
    final paused = _share(RawWorkState.paused);
    if (paused > 0) {
      for (final x in const [0.4, 0.6]) {
        canvas.drawLine(
          at(x, 0.5 - 0.17 * paused),
          at(x, 0.5 + 0.17 * paused),
          pen(quiet, paused)..strokeWidth = s * 0.11,
        );
      }
    }
    final done = _share(RawWorkState.done);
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
    final failed = _share(RawWorkState.failed);
    if (failed > 0) {
      _draw(
        canvas,
        Path()
          ..moveTo(s * 0.36, s * 0.36)
          ..lineTo(s * 0.64, s * 0.64)
          ..moveTo(s * 0.64, s * 0.36)
          ..lineTo(s * 0.36, s * 0.64),
        failed,
        pen(danger, failed),
      );
    }
    final needs = _share(RawWorkState.needsYou);
    if (needs > 0) {
      final sign = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: letter.copyWith(
            fontSize: s * 0.66,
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
      old.ink != ink ||
      old.quiet != quiet ||
      old.onDisc != onDisc ||
      old.danger != danger ||
      old.letter != letter;
}
