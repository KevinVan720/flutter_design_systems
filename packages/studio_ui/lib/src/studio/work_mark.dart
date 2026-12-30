import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step of
/// a plan. An illuminated push button: unlit with three dots it waits, two bars
/// in amber are a pause, a check in amber is done; lit amber with a question
/// mark it needs its reader, and lit red with a cross it has failed. At work it
/// is the spinner's ring of lamps.
///
/// When [state] changes, one legend goes dark and the next comes on. Under
/// Reduce Motion the ring stands still. A screen reader hears the state in
/// words, or [semanticLabel]; beside words that say it already, give an empty
/// one and the mark is silent.
///
/// ```dart
/// const StudioWorkMark(state: RawWorkState.working)
/// ```
class StudioWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const StudioWorkMark({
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

  /// This part's style, over [StudioComponentThemes.workMark]: `fill` the unlit
  /// key, `foreground` the legends on it, `iconColor` the light.
  ///
  /// Reads only `fill`, `foreground`, `iconColor` and `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.workMark], const {});
    final fill = layered.backgroundColor;
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ??
          theme.components.workMark?.motion ??
          theme.motion.overlay,
      turnTime: const Duration(milliseconds: 900),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _PushButtonPainter(
          details,
          colors: c,
          light: StudioLight.of(context),
          key: fill == null
              ? c.keyDecoration
              : c.keyDecoration.copyWith(fill: fill, fillLow: fill),
          legend: layered.foregroundColor ?? c.litLegend,
          lamp: layered.iconColor ?? c.indicator,
          sign: theme.textTheme.label,
          rounder:
              theme.radiusKey /
              StudioThemeData.defaultShapeScheme.corners.medium,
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

class _PushButtonPainter extends CustomPainter {
  _PushButtonPainter(
    this.details, {
    required this.colors,
    required this.light,
    required this.key,
    required this.legend,
    required this.lamp,
    required this.sign,
    required this.rounder,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final StudioColors colors;
  final StudioLight light;
  final StudioDecoration key;
  final Color legend;
  final Color lamp;
  final TextStyle sign;

  // How round the theme's keys are, as a multiple of Studio's own.
  final double rounder;

  double _share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    final box = Offset.zero & Size.square(side);
    // The key, in the light of what it says.
    var there = 0.0;
    var fill = key.fill, low = key.fillLow;
    for (final state in RawWorkState.values) {
      final share = _share(state);
      if (share <= 0 || state == RawWorkState.working) continue;
      there += share;
      final (on, onLow) = switch (state) {
        RawWorkState.needsYou => (lamp, lamp),
        RawWorkState.failed => (colors.danger, colors.danger),
        _ => (key.fill, key.fillLow),
      };
      fill = Color.lerp(fill, on, share / there)!;
      low = Color.lerp(low, onLow, share / there)!;
    }
    if (there > 0) {
      paintStudioDecoration(
        canvas,
        box.deflate(side * .04),
        key.copyWith(
          fill: fill,
          fillLow: low,
          radius: side * .24 * rounder,
          presence: there.clamp(0, 1),
        ),
        light,
      );
    }
    for (final state in RawWorkState.values) {
      // One legend is dark before the next comes on.
      final share = _share(state) * 2 - 1;
      if (share <= 0) continue;
      if (state == RawWorkState.working) {
        _ring(canvas, side, share);
      } else {
        _legend(canvas, side, state, share);
      }
    }
  }

  void _legend(Canvas canvas, double s, RawWorkState state, double share) {
    Color lit(Color color) => color.withValues(alpha: color.a * share);
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: sign.copyWith(
            fontSize: s * .72,
            height: 1,
            fontWeight: FontWeight.w700,
            color: lit(colors.onIndicator),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset((s - text.width) / 2, (s - text.height) / 2));
      text.dispose();
      return;
    }
    if (state == RawWorkState.waiting) {
      for (final x in const [.29, .5, .71]) {
        canvas.drawCircle(
          Offset(s * x, s / 2),
          s * .065,
          Paint()..color = lit(colors.onKey),
        );
      }
      return;
    }
    final strokes = switch (state) {
      RawWorkState.paused => const [
        [Offset(.39, .33), Offset(.39, .67)],
        [Offset(.61, .33), Offset(.61, .67)],
      ],
      RawWorkState.done => const [
        [Offset(.28, .53), Offset(.44, .68), Offset(.73, .35)],
      ],
      _ => const [
        [Offset(.33, .33), Offset(.67, .67)],
        [Offset(.67, .33), Offset(.33, .67)],
      ],
    };
    final path = Path();
    for (final points in strokes) {
      path.addPolygon([for (final p in points) p * s], false);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = lit(state == RawWorkState.failed ? colors.onDanger : legend),
    );
  }

  // The spinner's ring: a lamp lit after the other, three behind it dying away.
  void _ring(Canvas canvas, double s, double share) {
    const lamps = 8;
    final dot = math.max(1.6, s * .11);
    final head = (details.turn * lamps).floor();
    for (var i = 0; i < lamps; i++) {
      final at =
          Offset(s / 2, s / 2) +
          Offset.fromDirection(
            2 * math.pi * i / lamps - math.pi / 2,
            s / 2 - dot,
          );
      final behind = (head - i) % lamps;
      final strength = behind <= 3 ? 1 - behind / 4 : 0.0;
      if (strength > 0) {
        paintSoftShadow(
          canvas,
          RRect.fromRectXY(
            Rect.fromCircle(center: at, radius: dot * 1.6),
            dot * 1.6,
            dot * 1.6,
          ),
          color: lamp.withValues(alpha: .35 * strength * share),
          sigma: 2,
        );
      }
      final color = Color.lerp(colors.lampOff, lamp, strength)!;
      canvas.drawCircle(
        at,
        dot,
        Paint()..color = color.withValues(alpha: color.a * share),
      );
    }
  }

  @override
  bool shouldRepaint(_PushButtonPainter old) => true;
}
