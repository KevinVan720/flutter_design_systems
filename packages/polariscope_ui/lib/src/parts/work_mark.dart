import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/stress.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step of
/// a plan. A ring of clear plastic with three dots in it waits, and with two
/// bars it is a pause; at work a load runs round it with its bands of colour. A
/// full disc says what came of it: a check is done, a cross has failed, and in
/// the key's ink with a question mark it needs its reader.
///
/// Under Reduce Motion the load stands still in the ring and the states fade
/// into each other. A screen reader hears the state in words, or
/// [semanticLabel]; beside words that say it already, give an empty one and the
/// mark is silent.
///
/// ```dart
/// const PolariscopeWorkMark(state: RawWorkState.working)
/// ```
class PolariscopeWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const PolariscopeWorkMark({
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

  /// This part's style, over [PolariscopeThemeData.workMarkStyle]: `foreground`
  /// the dots and the bars, `fill` the disc that asks.
  ///
  /// Reads only `fill`, `foreground`, `motion`, [PolariscopeBands.asStyle] and
  /// [PolariscopeEffects.asStyle].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).workMarkStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    final side = MediaQuery.textScalerOf(context).scale(size);
    final band = math.max(3.0, side * .2);
    final middle = side / 2 - band / 2;
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ??
          theme.workMarkStyle?.motion ??
          RawMotion.timed(
            duration: theme.motion.release,
            curve: Curves.easeInOut,
          ),
      turnTime: const Duration(milliseconds: 1100),
      builder: (context, details) => SizedBox.square(
        dimension: side,
        child: AnimatedBuilder(
          animation: details.repaint,
          builder: (context, child) {
            final load = details.shareOf(RawWorkState.working).clamp(0.0, 1.0);
            final a = -math.pi / 2 + details.turn * 2 * math.pi;
            return Moulding(
              kind: PolariscopeWorkMark,
              mould: Mould(
                ground: groundOf(context),
                shape: MouldShape.ring,
                radius: side / 2,
                ringInner: side / 2 - band,
                // Clear at rest at every size: only the load that goes round has colour.
                bands: PolariscopeBands.none,
                loads: [
                  if (load > 0)
                    PolariscopeLoad(
                      Offset(
                        side / 2 + middle * math.cos(a),
                        side / 2 + middle * math.sin(a),
                      ),
                      .9 * load,
                      band * .9,
                    ),
                ],
              ),
              child: child,
            );
          },
          child: CustomPaint(
            size: Size.square(side),
            painter: _SignPainter(
              details,
              colors: c,
              sign: theme.textTheme.label,
              ink: layered.foregroundColor ?? c.inkSoft,
              asks: layered.backgroundColor,
            ),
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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _SignPainter extends CustomPainter {
  _SignPainter(
    this.details, {
    required this.colors,
    required this.sign,
    required this.ink,
    required this.asks,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final PolariscopeColors colors;
  final TextStyle sign;
  final Color ink;
  final Color? asks;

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
    final waiting = share(RawWorkState.waiting);
    final paused = share(RawWorkState.paused);
    if (waiting > 0) {
      final dot = Paint()..color = at(ink, waiting);
      for (final x in const [.34, .5, .66]) {
        canvas.drawCircle(Offset(s * x, s / 2), s * .055, dot);
      }
    }
    if (paused > 0) {
      final bar = Paint()
        ..color = at(ink, paused)
        ..strokeWidth = s * .1;
      for (final x in const [.41, .59]) {
        canvas.drawLine(Offset(s * x, s * .35), Offset(s * x, s * .65), bar);
      }
    }
    // A full disc over the ring, its sign cut into it.
    void disc(
      RawWorkState state,
      Color fill,
      void Function(Paint line) draw,
      Color line,
    ) {
      final by = share(state);
      if (by <= 0) return;
      canvas.drawCircle(centre, s * .48, Paint()..color = at(fill, by));
      draw(
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * .11
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = at(line, by),
      );
    }

    final asked = asks ?? c.key;
    disc(
      RawWorkState.needsYou,
      asked,
      (line) {
        final words = TextPainter(
          text: TextSpan(
            text: details.questionMark,
            style: sign.copyWith(
              fontSize: s * .7,
              height: 1,
              letterSpacing: 0,
              fontVariations: const [FontVariation.weight(700)],
              color: line.color,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        words.paint(canvas, centre - Offset(words.width / 2, words.height / 2));
        words.dispose();
      },
      asks == null
          ? c.onKey
          : RawPalette.mostReadable([c.onKey, c.ink, c.plate], on: [asked]),
    );
    Color on(Color fill) =>
        RawPalette.mostReadable([c.plate, c.ink], on: [fill]);
    disc(
      RawWorkState.done,
      c.success,
      (line) => canvas.drawPath(
        Path()
          ..moveTo(s * .29, s * .52)
          ..lineTo(s * .44, s * .66)
          ..lineTo(s * .72, s * .36),
        line,
      ),
      on(c.success),
    );
    disc(
      RawWorkState.failed,
      c.danger,
      (line) => canvas
        ..drawLine(Offset(s * .35, s * .35), Offset(s * .65, s * .65), line)
        ..drawLine(Offset(s * .65, s * .35), Offset(s * .35, s * .65), line),
      c.onDanger,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SignPainter old) => true;
}
