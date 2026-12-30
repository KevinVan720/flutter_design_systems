import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../style.dart';
import '../../theme.dart';

/// Sound as bars, for a voice message or, with [LedgerSoundBars.recording],
/// while one is recorded.
///
/// It doesn't play or record: give it the [levels] and where your player is,
/// and put the play button beside it.
///
/// ```dart
/// LedgerSoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
class LedgerSoundBars extends StatelessWidget {
  /// The bars of a sound that is played.
  const LedgerSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// The bars while a sound is recorded, [level] loud now.
  const LedgerSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is from its start to its end, each from 0 to 1.
  final List<double> levels;

  /// Where the player is.
  final Duration position;

  /// How long the sound is.
  final Duration duration;

  /// Called with where to play from; null: one can't move in it.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, from 0 to 1, while recording.
  final double? level;

  /// The name for a screen reader; null takes one in the app's language.
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.soundBars]. `backgroundColor` is
  /// what was played, `sideColor` the rest.
  ///
  /// Uses only `backgroundColor` and `sideColor`.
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
