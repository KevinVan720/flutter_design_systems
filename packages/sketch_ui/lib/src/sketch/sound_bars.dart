import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'pencil.dart';
import 'theme.dart';

/// The sound of a voice message as bars, to play it and move through it, or one that is being recorded
/// ([SketchSoundBars.recording]).
///
/// It doesn't play or record: give it the [levels] and the [position], and put the play button and the time beside it.
/// With [onSeek], a press, a drag and the arrow keys move through it.
///
/// ```dart
/// SketchSoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
///
/// {@category Lists and data}
class SketchSoundBars extends StatelessWidget {
  /// A sound with [levels], played up to [position].
  const SketchSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is being recorded, at [level] now, from 0 to 1. Ten times a second a new bar comes in at the end.
  const SketchSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud it is over its length, from 0 to 1, in as many steps as you have.
  final List<double> levels;

  /// Where the player stands.
  final Duration position;

  /// The whole length.
  final Duration duration;

  /// Called with the position to play from; null doesn't let the user move through it.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, while recording.
  final double? level;

  /// The name for a screen reader; null says "Voice message" or "Recording" in the user's language.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.soundBarsStyle]. Uses only `backgroundColor`, for what was played, and
  /// `sideColor`, for the rest.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.soundBarsStyle], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _StrokesPainter(
            details,
            heard: own.backgroundColor ?? c.accent,
            ahead: own.sideColor ?? c.textMuted.withValues(alpha: .45),
            focus: c.accent,
            roughness: theme.effects.line,
            direction: Directionality.of(context),
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 6,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 6,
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

class _StrokesPainter extends CustomPainter {
  const _StrokesPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.focus,
    required this.roughness,
    required this.direction,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color ahead;
  final Color focus;
  final double roughness;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final count = details.bars.length;
    if (count == 0) return;
    final each = size.width / count;
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final along = (i + .5 - details.shift) * each;
      final x = direction == TextDirection.rtl ? size.width - along : along;
      final tall = math.max(3.0, (size.height - 6) * level);
      // A stroke leans and sits as its own level has it, so it stays the same as the row moves over.
      final random = SketchRandom(0x7362 + (level * 9973).round());
      final lean = (random.next() - .5) * 2.4 * roughness;
      final off = (random.next() - .5) * 3 * roughness;
      final top = Offset(x + lean / 2, size.height / 2 + off - tall / 2);
      final foot = Offset(x - lean / 2, size.height / 2 + off + tall / 2);
      canvas.drawLine(
        top,
        foot,
        pen
          ..color = ahead
          ..strokeWidth = 1.8,
      );
      final over = (details.played * count - i).clamp(0.0, 1.0);
      if (over <= 0) continue;
      canvas.drawLine(
        top,
        Offset.lerp(top, foot, over)!,
        pen
          ..color = heard
          ..strokeWidth = 2.6,
      );
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      // The look's second pass of the pencil, under the row.
      canvas.drawPath(
        SketchPencil.zigzag(
          0x666f,
          Rect.fromLTWH(0, size.height - 1, size.width, 5),
          direction,
        ),
        pen
          ..color = focus
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_StrokesPainter old) => true;
}
