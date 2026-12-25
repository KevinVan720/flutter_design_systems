import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../style.dart';
import '../../theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([LedgerSoundBars.recording]). Fine strokes
/// on a base line, inked as far as they were heard and dotted after that, as
/// the slider's rule is.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// LedgerSoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
class LedgerSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const LedgerSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// Sound coming in now, at [level], 0 to 1: a bar comes in at the end ten
  /// times a second and the others move over.
  const LedgerSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud it is through its length, 0 to 1, as many as there are.
  final List<double> levels;

  /// Where the player stands.
  final Duration position;

  /// The whole length.
  final Duration duration;

  /// Told where to play from; null: it can't be moved through.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, while recording.
  final double? level;

  /// What a screen reader calls it; null: a voice message or a recording, in
  /// the reader's language.
  final String? semanticLabel;

  /// This part's style, over [LedgerComponentThemes.soundBars]: `backgroundColor` what was
  /// heard, `sideColor` the rest.
  ///
  /// Reads only `backgroundColor` and `sideColor`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final own = RawStyleOf([
      style,
      context.ledgerTheme.components.soundBars,
    ], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            heard: own.backgroundColor ?? t.textPrimary,
            rest: own.sideColor ?? t.textTertiary,
            focus: t.textPrimary,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 5,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 5,
            height: 40,
            builder: paint,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('levels', levels.length))
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(ObjectFlagProperty<ValueChanged<Duration>?>.has('onSeek', onSeek))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.focus,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color rest;
  final Color focus;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final count = details.bars.length;
    final each = size.width / count;
    final foot = size.height - 1;
    const pitch = 4.0;
    canvas
      ..save()
      ..clipRect(whole);
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final inked = details.played * size.width;
    canvas.drawLine(
      Offset(0, foot),
      Offset(inked, foot),
      Paint()
        ..strokeWidth = 1.5
        ..color = heard,
    );
    for (final (i, level) in details.bars.indexed) {
      final x = (i + .5 - details.shift) * each;
      final top = foot - math.max(3, (size.height - 2) * level);
      final share = (details.played * count - i).clamp(0.0, 1.0);
      // Dotted until it was heard; the ink runs up it from the base line.
      final ink = foot - (foot - top) * share;
      for (var y = foot; y >= top; y -= pitch) {
        if (y > ink) continue;
        canvas.drawCircle(Offset(x, y), .8, Paint()..color = rest);
      }
      if (share > 0) {
        canvas.drawLine(
          Offset(x, foot),
          Offset(x, ink),
          Paint()
            ..strokeWidth = 1.75
            ..color = heard,
        );
      }
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      // The accountant's double rule, as under any focused control.
      const line = LedgerChromeMetrics.focusRing;
      const gap = LedgerChromeMetrics.focusGap;
      for (final top in const [gap, 2 * gap + line]) {
        canvas.drawRect(
          Rect.fromLTWH(0, size.height + top, size.width, line),
          Paint()..color = focus,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
