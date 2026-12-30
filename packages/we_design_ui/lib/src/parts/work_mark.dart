import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';

/// The state of a task, for a [WeTaskMark].
///
/// {@category Feedback}
typedef WeTaskState = RawWorkState;

/// A small icon for the state of a task: waiting, running, paused, done, failed
/// or waiting for the user.
///
/// ```dart
/// const WeTaskMark(state: WeTaskState.working)
/// ```
///
/// {@category Feedback}
class WeTaskMark extends StatelessWidget {
  /// A mark for [state].
  const WeTaskMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// The state.
  final WeTaskState state;

  /// The width and height. It grows with the user's text size.
  final double size;

  /// The name for a screen reader; the state in the app's language when null.
  /// Use an empty one when a text beside it says the same.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.workMarkStyle]. `backgroundColor` is for the
  /// marks of a task that is done, has failed or needs an answer, and
  /// `foregroundColor` for the others.
  ///
  /// Uses only these and `motion`.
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
