import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawWorkState;

/// A mark that says where a piece of work stands: an upload, a build, a step of
/// a plan. A jewel lamp in a metal collar: unlit with three dots it waits,
/// unlit with two bars it is paused, orange with a question mark it needs its
/// reader, green with a check it is done and red with a cross it has failed. At
/// work it is the light of [ApplianceProgressRing] in its slot.
///
/// When [state] changes, the lamp fades over to its new light and the sign with
/// it. Under Reduce Motion the light in the slot stands still. A screen reader
/// hears the state in words, or [semanticLabel]; beside words that say it
/// already, give an empty one and the mark is silent.
///
/// ```dart
/// const ApplianceWorkMark(state: RawWorkState.working)
/// ```
class ApplianceWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const ApplianceWorkMark({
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

  /// This part's style, over [ApplianceThemeData.workMarkStyle]: `fill` the
  /// unlit lens, `foreground` the signs on it, `iconColor` the light of work
  /// under way.
  ///
  /// Reads only `fill`, `foreground`, `iconColor` and `motion`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.workMarkStyle], const {});
    return RawWorkMark(
      state: state,
      semanticLabel: semanticLabel,
      motion: style?.motion ?? theme.workMarkStyle?.motion ?? theme.motion.lid,
      turnTime: const Duration(milliseconds: 1100),
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _JewelPainter(
          details,
          colors: c,
          glow: theme.lamp.glow,
          unlit: layered.backgroundColor ?? c.lampOff,
          sign: layered.foregroundColor ?? c.text,
          light: layered.iconColor ?? c.signal,
          letter: theme.textTheme.label,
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

class _JewelPainter extends CustomPainter {
  _JewelPainter(
    this.details, {
    required this.colors,
    required this.glow,
    required this.unlit,
    required this.sign,
    required this.light,
    required this.letter,
  }) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final ApplianceColors colors;
  final double glow;
  final Color unlit;
  final Color sign;
  final Color light;
  final TextStyle letter;

  double _share(RawWorkState state) => details.shareOf(state).clamp(0.0, 1.0);

  // The lamp's light in each state, null: unlit.
  Color? _lightOf(RawWorkState state) => switch (state) {
    RawWorkState.needsYou => colors.signal,
    RawWorkState.done => colors.ready,
    RawWorkState.failed => colors.danger,
    _ => null,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    final box = Offset.zero & Size.square(side);
    final run = _share(RawWorkState.working);
    if (run > 0) _slot(canvas, box, run);
    var there = 0.0, lit = 0.0;
    var glass = unlit;
    for (final state in RawWorkState.values) {
      final share = _share(state);
      if (share <= 0 || state == RawWorkState.working) continue;
      there += share;
      final own = _lightOf(state);
      if (own != null) lit += share;
      glass = Color.lerp(glass, own ?? unlit, share / there)!;
    }
    if (there == 0) return;
    canvas.saveLayer(
      box.inflate(side * .4),
      Paint()..color = Color.fromRGBO(0, 0, 0, there.clamp(0, 1)),
    );
    _jewel(canvas, box, glass, lit / there);
    for (final state in RawWorkState.values) {
      // One sign is gone before the next comes.
      final share = _share(state) * 2 - 1;
      if (share <= 0 || state == RawWorkState.working) continue;
      _sign(canvas, side, state, share);
    }
    canvas.restore();
  }

  void _jewel(Canvas canvas, Rect box, Color glass, double lit) {
    final centre = box.center;
    final r = box.width / 2;
    final dark = colors.brightness == Brightness.dark;
    if (lit > 0 && glow > 0) {
      paintSoftShadow(
        canvas,
        RRect.fromRectXY(
          Rect.fromCircle(center: centre, radius: r * (1 + .12 * glow)),
          r * (1 + .12 * glow),
          r * (1 + .12 * glow),
        ),
        color: glass.withValues(
          alpha: ((dark ? .5 : .32) * lit * glow).clamp(0, 1),
        ),
        sigma: r * .4 * glow,
      );
    }
    // The metal collar, lit from above.
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..shader = ui.Gradient.linear(box.topCenter, box.bottomCenter, [
          colors.metalLight,
          colors.metalDark,
        ]),
    );
    final lens = r * .86;
    final hue = HSLColor.fromColor(glass);
    Color by(double d) =>
        hue.withLightness((hue.lightness + d).clamp(0, 1)).toColor();
    canvas
      ..drawCircle(
        centre,
        lens,
        Paint()
          ..shader = ui.Gradient.radial(
            centre.translate(0, -lens * .35),
            lens * 1.35,
            [by(.09), glass, by(-.08)],
            const [0, .5, 1],
          ),
      )
      ..drawCircle(
        centre,
        lens,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(.5, r * .06)
          ..color = colors.shade.withValues(alpha: dark ? .55 : .35),
      );
  }

  void _sign(Canvas canvas, double s, RawWorkState state, double share) {
    final on = switch (state) {
      RawWorkState.needsYou => colors.onSignal,
      RawWorkState.done || RawWorkState.failed => colors.onDanger,
      _ => sign,
    };
    final color = on.withValues(alpha: on.a * share);
    if (state == RawWorkState.needsYou) {
      final text = TextPainter(
        text: TextSpan(
          text: details.questionMark,
          style: letter.copyWith(
            fontSize: s * .7,
            height: 1,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset((s - text.width) / 2, (s - text.height) / 2));
      text.dispose();
      return;
    }
    if (state == RawWorkState.waiting) {
      for (final x in const [.3, .5, .7]) {
        canvas.drawCircle(
          Offset(s * x, s / 2),
          s * .06,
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
        [Offset(.31, .52), Offset(.45, .66), Offset(.7, .37)],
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
        ..strokeWidth = s * .11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  // The progress ring's light in its slot.
  void _slot(Canvas canvas, Rect box, double share) {
    final stroke = math.max(3.0, box.width * .16);
    final ring = box.deflate(stroke / 2);
    Color seen(Color color) => color.withValues(alpha: color.a * share);
    canvas
      ..drawOval(
        ring,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = seen(colors.slot),
      )
      ..drawArc(
        ring,
        details.turn * 2 * math.pi - math.pi / 2,
        math.pi / 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * .56
          ..strokeCap = StrokeCap.round
          ..color = seen(light),
      );
  }

  @override
  bool shouldRepaint(_JewelPainter old) => true;
}
