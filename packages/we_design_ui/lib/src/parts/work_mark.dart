import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';

/// Where a piece of work stands: what a [WeTaskMark] shows.
///
/// {@category Feedback}
typedef WeTaskState = RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step
/// of a plan. An empty ring waits, and turns at work; two bars in
/// it are a pause; a check on green is done, a cross on red has failed, and a
/// question mark on orange needs its reader.
///
/// It is the mark of an agent's work, and of any other, that ui_core calls
/// `RawWorkMark`.
///
/// When [state] changes one sign is drawn as the other goes. Under Reduce
/// Motion nothing turns and the states fade into each other.
///
/// A screen reader hears the state in words, or [semanticLabel]; beside words
/// that say it already, give an empty one and the mark is silent.
///
/// ```dart
/// const WeTaskMark(state: WeTaskState.working)
/// ```
///
/// {@category Feedback}
class WeTaskMark extends StatelessWidget {
  /// A mark for work in [state].
  const WeTaskMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Where the work stands.
  final WeTaskState state;

  /// Its side, at the reader's normal text size; it grows with the text.
  final double size;

  /// What a screen reader hears; null: the state in words; empty: nothing.
  final String? semanticLabel;

  /// Its look over [WeThemeData.workMarkStyle]:
  /// [RawStyle.backgroundColor] the disc of a state that has one,
  /// [RawStyle.foregroundColor] the ring and the bars.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).workMarkStyle,
    ], const {});
    final c = part.colors;
    final side = MediaQuery.textScalerOf(context).scale(size);
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: part.look.motion ?? weChangeMotion,
      builder: (context, details) => CustomPaint(
        size: Size.square(side),
        painter: _SignPainter(
          details,
          ring: part.ink(c.inkFaint),
          done: part.look.backgroundColor ?? c.accent,
          danger: part.look.backgroundColor ?? c.danger,
          asks: part.look.backgroundColor ?? c.warning,
          letter: part.type.body,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// The sign of each state, as far as it is there.
class _SignPainter extends CustomPainter {
  _SignPainter(
    this.details, {
    required this.ring,
    required this.done,
    required this.danger,
    required this.asks,
    required this.letter,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ring, done, danger, asks;
  final TextStyle letter;

  static const Color _white = Color(0xFFFFFFFF);

  double _share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    final middle = Offset(s / 2, s / 2);
    // WeUI's circle: 20 of 24 wide, its line 1.2.
    final radius = s * 10 / 24;
    Color at(Color color, double share) =>
        color.withValues(alpha: color.a * share);
    Paint pen(Color color, double share, double wide) => Paint()
      ..color = at(color, share)
      ..style = PaintingStyle.stroke
      ..strokeWidth = wide;

    final empty = _share(RawWorkState.waiting) + _share(RawWorkState.paused);
    final line = s * 1.2 / 24;
    if (empty > 0) {
      canvas.drawCircle(
        middle,
        radius - line / 2,
        pen(ring, empty.clamp(0.0, 1.0), line),
      );
    }
    final paused = _share(RawWorkState.paused);
    if (paused > 0) {
      for (final x in const [-1, 1]) {
        canvas.drawRect(
          Rect.fromCenter(
            center: middle.translate(x * s * 0.1, 0),
            width: s * 0.1,
            height: s * 0.36,
          ),
          Paint()..color = at(ring, paused),
        );
      }
    }
    final working = _share(RawWorkState.working);
    if (working > 0) {
      canvas
        ..drawCircle(middle, radius - line, pen(ring, working * 0.3, line * 2))
        ..drawArc(
          Rect.fromCircle(center: middle, radius: radius - line),
          details.turn * 2 * math.pi - math.pi / 2,
          math.pi / 2,
          false,
          pen(done, working, line * 2)..strokeCap = StrokeCap.round,
        );
    }
    void disc(Color color, double share, Path sign) {
      canvas
        ..drawCircle(middle, radius, Paint()..color = at(color, share))
        ..drawPath(
          sign,
          pen(_white, share, s * 1.8 / 24)..strokeJoin = StrokeJoin.miter,
        );
    }

    final finished = _share(RawWorkState.done);
    if (finished > 0) {
      disc(
        done,
        finished,
        Path()
          ..moveTo(s * 0.31, s * 0.51)
          ..lineTo(s * 0.445, s * 0.64)
          ..lineTo(s * 0.7, s * 0.385),
      );
    }
    final failed = _share(RawWorkState.failed);
    if (failed > 0) {
      disc(
        danger,
        failed,
        Path()
          ..moveTo(s * 0.36, s * 0.36)
          ..lineTo(s * 0.64, s * 0.64)
          ..moveTo(s * 0.64, s * 0.36)
          ..lineTo(s * 0.36, s * 0.64),
      );
    }
    final needs = _share(RawWorkState.needsYou);
    if (needs > 0) {
      disc(asks, needs, Path());
      final sign = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: letter.copyWith(
            fontSize: s * 0.6,
            fontWeight: FontWeight.w500,
            height: 1,
            color: at(_white, needs),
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

  @override
  bool shouldRepaint(_SignPainter old) =>
      old.details != details ||
      old.ring != ring ||
      old.done != done ||
      old.danger != danger ||
      old.asks != asks ||
      old.letter != letter;
}
