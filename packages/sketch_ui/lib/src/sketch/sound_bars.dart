import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'pencil.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being recorded ([SketchSoundBars.recording]).
/// Upright pencil strokes, gone over in the accent as far as they are heard and faint after that.
///
/// It plays and records nothing itself: give it the [levels] and where the player stands, and put the play button and the
/// time beside it. A press, a drag, the arrow keys (a second) and the page keys (five) move through it when [onSeek] is
/// given; a screen reader hears the time and the length.
///
/// ```dart
/// SketchSoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
///
/// {@category Lists and data}
class SketchSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const SketchSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// Sound coming in now, at [level], 0 to 1: a bar comes in at the end ten times a second and the others move over.
  const SketchSoundBars.recording(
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

  /// What a screen reader calls it; null: a voice message or a recording, in the reader's language.
  final String? semanticLabel;

  /// This part's style, over [SketchThemeData.soundBarsStyle]: `backgroundColor` what is heard, `sideColor` the rest.
  ///
  /// Reads only `fill` and `edge`.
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
