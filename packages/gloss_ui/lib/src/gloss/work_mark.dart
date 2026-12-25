import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step of
/// a plan. A bead in a socket: the empty socket with three dots waits, a pearl
/// bead with two bars is a pause, an amber one with a question mark needs its
/// reader, a jade one with a check is done and a ruby one with a cross has
/// failed. At work it is the spinner's drop in its groove.
///
/// When [state] changes, the bead sinks and the next one comes up. Under Reduce
/// Motion only their colours pass into each other and the drop stands still. A
/// screen reader hears the state in words, or [semanticLabel]; beside words
/// that say it already, give an empty one and the mark is silent.
///
/// ```dart
/// const GlossWorkMark(state: RawWorkState.working)
/// ```
class GlossWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const GlossWorkMark({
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

  /// This part's style, over [GlossThemeData.workMarkStyle]: `fill` the bead of
  /// a finished piece of work, `iconColor` the drop of one at work,
  /// `foreground` the signs on pearl.
  ///
  /// Reads only `fill`, `foreground`, `iconColor` and `motion`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion:
          style?.motion ?? theme.workMarkStyle?.motion ?? theme.motion.panel,
      turnTime: const Duration(milliseconds: 1100),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _BeadPainter(
          details,
          theme: theme,
          finished: layered.backgroundColor,
          drop: layered.iconColor,
          ink: layered.foregroundColor,
          still: rawReduceMotionOf(context),
          highContrast: MediaQuery.highContrastOf(context),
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

class _BeadPainter extends CustomPainter {
  _BeadPainter(
    this.details, {
    required this.theme,
    required this.finished,
    required this.drop,
    required this.ink,
    required this.still,
    required this.highContrast,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final GlossThemeData theme;
  final Color? finished;
  final Color? drop;
  final Color? ink;
  final bool still;
  final bool highContrast;

  double _share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);

  GlossSurfaceDecoration _beadOf(RawWorkState state) {
    final c = theme.colors;
    final pearl = GlossSurfaceDecoration.pearl(c);
    return switch (state) {
      RawWorkState.paused => pearl.copyWith(foreground: ink),
      RawWorkState.needsYou =>
        GlossSurfaceDecoration.gel(c)
            .glazed(glossToneColor(c, GlossBannerTone.warning))
            .copyWith(
              edge: Color.lerp(
                glossToneColor(c, GlossBannerTone.warning),
                c.shadow,
                .35,
              ),
              glow: pearl.glow,
              foreground: c.brightness == Brightness.light ? c.onJade : c.page,
            ),
      RawWorkState.done =>
        finished == null
            ? GlossSurfaceDecoration.gel(c)
            : GlossSurfaceDecoration.gel(c).glazed(finished!),
      RawWorkState.failed => GlossSurfaceDecoration.ruby(c),
      _ => GlossSurfaceDecoration.well(
        c,
      ).copyWith(foreground: ink ?? c.textSecondary),
    };
  }

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    final box = Offset.zero & Size.square(side);
    final run = _share(RawWorkState.working);
    if (run > 0) _groove(canvas, box, run);
    // One bead passes into the next.
    GlossSurfaceDecoration? bead;
    var there = 0.0, most = 0.0;
    for (final state in RawWorkState.values) {
      final share = _share(state);
      most = math.max(most, share);
      if (share <= 0 || state == RawWorkState.working) continue;
      there += share;
      final next = _beadOf(state);
      bead = bead == null
          ? next
          : GlossSurfaceDecoration.lerp(bead, next, share / there);
    }
    if (bead == null) return;
    canvas.saveLayer(
      box.inflate(side * .25),
      Paint()..color = Color.fromRGBO(0, 0, 0, there.clamp(0, 1)),
    );
    // It is deepest in its socket half way.
    final up = still ? 1.0 : .84 + .16 * (2 * most - 1).clamp(0, 1);
    paintGlossSurface(
      canvas,
      Rect.fromCenter(
        center: box.center,
        width: side * .92 * up,
        height: side * .92 * up,
      ),
      bead,
      brightness: theme.colors.brightness,
      glaze: theme.glaze,
      highContrast: highContrast,
    );
    for (final state in RawWorkState.values) {
      final share = _share(state) * 2 - 1;
      if (share <= 0 || state == RawWorkState.working) continue;
      _sign(canvas, side, state, _beadOf(state).foreground, share);
    }
    canvas.restore();
  }

  void _sign(Canvas canvas, double s, RawWorkState state, Color on, double t) {
    final color = on.withValues(alpha: on.a * t);
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: theme.textTheme.label.copyWith(
            fontSize: s * .7,
            height: 1,
            fontWeight: FontWeight.w700,
            fontVariations: glossWeightAxis(FontWeight.w700),
            color: color,
            shadows: const [],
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
          Paint()..color = color,
        );
      }
      return;
    }
    final path = Path();
    for (final points in switch (state) {
      RawWorkState.paused => const [
        [Offset(.4, .34), Offset(.4, .66)],
        [Offset(.6, .34), Offset(.6, .66)],
      ],
      RawWorkState.done => const [
        [Offset(.3, .52), Offset(.44, .66), Offset(.7, .37)],
      ],
      _ => const [
        [Offset(.35, .35), Offset(.65, .65)],
        [Offset(.65, .35), Offset(.35, .65)],
      ],
    }) {
      path.addPolygon([for (final p in points) p * s], false);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .115
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  // The spinner's: a drop of gel running round a groove.
  void _groove(Canvas canvas, Rect box, double share) {
    final c = theme.colors;
    final light = c.brightness == Brightness.light;
    final width = math.max(3.0, box.width * .16);
    final r = (box.width - width) / 2;
    final ring = Rect.fromCircle(center: box.center, radius: r);
    canvas
      ..saveLayer(box, Paint()..color = Color.fromRGBO(0, 0, 0, share))
      ..drawCircle(
        box.center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..shader = ui.Gradient.linear(ring.topCenter, ring.bottomCenter, [
            Color.lerp(c.well, c.wellShade, light ? .35 : .5)!,
            Color.lerp(c.well, c.lip, light ? .45 : .8)!,
          ]),
      );
    const sweep = math.pi * .62;
    final start = (details.turn == 0 ? .33 : details.turn) * 2 * math.pi;
    final gel = drop ?? (light ? c.jade : c.jadeTop);
    canvas
      ..drawArc(
        ring,
        start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * .82
          ..shader = SweepGradient(
            endAngle: sweep,
            transform: GradientRotation(start),
            colors: [gel.withValues(alpha: 0), gel, gel],
            stops: const [0, .7, 1],
          ).createShader(ring),
      )
      ..drawCircle(
        box.center + Offset.fromDirection(start + sweep, r),
        width * .41,
        Paint()..color = gel,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BeadPainter old) => true;
}
