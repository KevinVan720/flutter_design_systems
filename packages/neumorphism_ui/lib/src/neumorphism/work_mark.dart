import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'frames.dart';
import 'helpers/relief.dart';
import 'helpers/part_layout.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step of
/// a plan. A groove pressed into the surface with three dots waits, and round
/// two bars it is a pause; at work the accent runs in it. A disc raised out of
/// the surface says that it is over: a check is done, a cross has failed, and
/// in the accent with a question mark it needs its reader.
///
/// Under Reduce Motion the accent stands still in the groove and the states
/// fade into each other. A screen reader hears the state in words, or
/// [semanticLabel]; beside words that say it already, give an empty one and the
/// mark is silent.
///
/// ```dart
/// const NeumorphicWorkMark(state: RawWorkState.working)
/// ```
class NeumorphicWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const NeumorphicWorkMark({
    super.key,
    required this.state,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// Where the work stands.
  final RawWorkState state;

  /// Its side, at the reader's normal text size; it grows with the text.
  final double size;

  /// What a screen reader hears; null: the state in the reader's language;
  /// empty: nothing.
  final String? semanticLabel;

  /// This part's style, over [NeumorphicThemeData.workMarkStyle]: `fill` the
  /// accent in the groove and the disc that asks, `foreground` the dots, the
  /// bars and the check.
  ///
  /// Reads only `fill`, `foreground`, `depth`, `shadows` and `motion`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ??
          theme.workMarkStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.travel,
            curve: theme.motion.standard,
          ),
      turnTime: const Duration(milliseconds: 1400),
      builder: (context, details) {
        final side = MediaQuery.textScalerOf(context).scale(size);
        return neumorphicOwnSize(
          width: side,
          height: side,
          child: CustomPaint(
            painter: _GroovePainter(
              details,
              colors: c,
              text: theme.textTheme.title,
              accent: layered.backgroundColor,
              ink: layered.foregroundColor,
              flat: NeumorphicFlatScope.of(context),
              highContrast: theme.highContrast,
              elevation: neumorphicElevation(theme, layered),
            ),
          ),
        );
      },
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _GroovePainter extends CustomPainter {
  _GroovePainter(
    this.details, {
    required this.colors,
    required this.text,
    required this.accent,
    required this.ink,
    required this.flat,
    required this.highContrast,
    required this.elevation,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final NeumorphicColors colors;
  final TextStyle text;
  final Color? accent;
  final Color? ink;
  final bool flat;
  final bool highContrast;
  final NeumorphicReliefDepth elevation;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final s = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - s) / 2, (size.height - s) / 2);
    double share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);
    Color at(Color color, double by) => color.withValues(alpha: color.a * by);
    final centre = Offset(s / 2, s / 2);
    final width = math.max(2.0, s * .13);
    final rect = (Offset.zero & Size.square(s)).deflate(s * .05 + width / 2);
    final waiting = share(RawWorkState.waiting);
    final working = share(RawWorkState.working);
    final paused = share(RawWorkState.paused);
    final asking = share(RawWorkState.needsYou);
    final finished = share(RawWorkState.done);
    final broken = share(RawWorkState.failed);
    final quiet = ink ?? c.textTertiary;

    final pressed = (waiting + working + paused).clamp(0.0, 1.0);
    if (pressed > 0) {
      neumorphicPaintPressed(
        canvas,
        Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(rect.inflate(width / 2))
          ..addOval(rect.deflate(width / 2)),
        c,
        light: (const Offset(-1, -1), 2),
        dark: (const Offset(1, 1), 2),
        surface: const LinearGradient(
          colors: [Color(0x00000000), Color(0x00000000)],
        ).createShader(rect),
        flat: flat,
        elevation: elevation.copyWith(strength: elevation.strength * pressed),
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = highContrast ? width : 1
          ..color = at(
            highContrast ? c.edge : quiet,
            pressed * (highContrast ? 1 : .55),
          ),
      );
    }
    if (waiting > 0) {
      final dot = Paint()..color = at(quiet, waiting);
      for (final x in const [.33, .5, .67]) {
        canvas.drawCircle(Offset(s * x, s / 2), s * .058, dot);
      }
    }
    if (working > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + details.turn * 2 * math.pi,
        .3 * 2 * math.pi * working,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..color = at(accent ?? c.mark, working),
      );
    }
    if (paused > 0) {
      final bar = Paint()
        ..color = at(quiet, paused)
        ..strokeWidth = s * .1
        ..strokeCap = StrokeCap.round;
      for (final x in const [.41, .59]) {
        canvas.drawLine(Offset(s * x, s * .39), Offset(s * x, s * .61), bar);
      }
    }
    // A disc that comes up out of the surface.
    void disc(
      double by,
      Color? fill,
      void Function(Paint sign) draw,
      Color colour,
    ) {
      if (by <= 0) return;
      neumorphicPaintRaised(
        canvas,
        Path()..addOval(Rect.fromCircle(center: centre, radius: s * .45)),
        c,
        light: (const Offset(-1.5, -1.5), 3),
        dark: (const Offset(1.5, 1.5), 4),
        base: fill == null ? null : at(fill, by),
        surface: fill == null
            ? LinearGradient(
                colors: [at(c.surfaceStart, by), at(c.surfaceEnd, by)],
              ).createShader(rect)
            : LinearGradient(colors: [at(fill, by), at(fill, by)])
                  .createShader(rect),
        flat: flat,
        elevation: elevation.copyWith(strength: elevation.strength * by),
      );
      if (fill == null) {
        canvas.drawCircle(
          centre,
          s * .45 - .5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = at(
              highContrast ? c.edge : quiet,
              by * (highContrast ? 1 : .55),
            ),
        );
      }
      draw(
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * .11
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = at(colour, by),
      );
    }

    final asked = accent ?? c.pigment;
    disc(
      asking,
      asked,
      (sign) {
        final words = TextPainter(
          text: TextSpan(
            text: details.questionMark,
            style: text.copyWith(
              fontSize: s * .68,
              height: 1,
              letterSpacing: 0,
              fontWeight: FontWeight.w800,
              color: sign.color,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        words.paint(canvas, centre - Offset(words.width / 2, words.height / 2));
        words.dispose();
      },
      accent == null
          ? c.onPigment
          : RawPalette.mostReadable([c.onPigment, c.text], on: [asked]),
    );
    disc(
      finished,
      null,
      (sign) => canvas.drawPath(
        Path()
          ..moveTo(s * .3, s * .52)
          ..lineTo(s * .44, s * .65)
          ..lineTo(s * .7, s * .37),
        sign,
      ),
      ink ?? c.pigmentText,
    );
    disc(
      broken,
      null,
      (sign) => canvas
        ..drawLine(Offset(s * .36, s * .36), Offset(s * .64, s * .64), sign)
        ..drawLine(Offset(s * .64, s * .36), Offset(s * .36, s * .64), sign),
      c.danger,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GroovePainter old) => true;
}
