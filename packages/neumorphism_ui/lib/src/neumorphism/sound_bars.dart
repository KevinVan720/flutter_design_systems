import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'frames.dart';
import 'helpers/inner_shade.dart';
import 'theme.dart';

/// The sound of a voice message as bars, to play it and move through it, or one
/// that is being recorded ([NeumorphicSoundBars.recording]).
///
/// It doesn't play or record: give it the [levels] and the [position], and put
/// the play button and the time beside it. With [onSeek], a press, a drag and
/// the arrow keys move through it.
///
/// ```dart
/// NeumorphicSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class NeumorphicSoundBars extends StatelessWidget {
  /// A sound with [levels], played up to [position].
  const NeumorphicSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is being recorded, at [level] now, from 0 to 1. Ten times a
  /// second a new bar comes in at the end.
  const NeumorphicSoundBars.recording(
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

  /// The current position.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the position to play from; null doesn't let the user move
  /// through it.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, from 0 to 1, while recording.
  final double? level;

  /// The name for a screen reader; null says "Voice message" or "Recording" in
  /// the user's language.
  final String? semanticLabel;

  /// The style; it overrides [NeumorphicThemeData.soundBarsStyle]. Uses only
  /// `backgroundColor`, for what was played, and `sideColor`, for the rest.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        SizedBox.expand(
          child: CustomPaint(
            painter: _GroovesPainter(
              details,
              colors: c,
              heard: layered.backgroundColor ?? c.mark,
              ahead: layered.sideColor ?? c.quiet,
              corner: theme.shapes.control,
              flat: NeumorphicFlatScope.of(context),
              direction: Directionality.of(context),
            ),
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 7,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 7,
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _GroovesPainter extends CustomPainter {
  const _GroovesPainter(
    this.details, {
    required this.colors,
    required this.heard,
    required this.ahead,
    required this.corner,
    required this.flat,
    required this.direction,
  });

  final RawSoundBarsDetails details;
  final NeumorphicColors colors;
  final Color heard;
  final Color ahead;
  final double corner;
  final bool flat;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    final whole = Offset.zero & size;
    if (details.states.contains(WidgetState.focused)) {
      neumorphicPaintHollowFocus(
        canvas,
        neumorphicRound(
          RRect.fromRectAndRadius(whole.inflate(6), Radius.circular(corner)),
        ),
        colors,
        alone: true,
      );
    }
    final each = size.width / count;
    final grooves = Path();
    final filled = Path();
    for (final (i, level) in details.bars.indexed) {
      final along = (i + .5 - details.shift) * each;
      final x = direction == TextDirection.rtl ? size.width - along : along;
      final bar = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, size.height / 2),
          width: 4,
          height: math.max(4.0, (size.height - 4) * level),
        ),
        const Radius.circular(2),
      );
      grooves.addRRect(bar);
      final over = (details.played * count - i).clamp(0.0, 1.0);
      if (over <= 0) continue;
      if (over == 1) {
        filled.addRRect(bar);
      } else {
        final tall = bar.height * over;
        filled.addRRect(
          RRect.fromLTRBR(
            bar.left,
            bar.center.dy - tall / 2,
            bar.right,
            bar.center.dy + tall / 2,
            const Radius.circular(2),
          ),
        );
      }
    }
    canvas
      ..save()
      ..clipRect(whole);
    // The far wall of each groove takes the light.
    if (!flat) {
      canvas.drawPath(
        grooves.shift(-colors.lit(const Offset(-1, -1))),
        Paint()..color = colors.innerHighlight,
      );
    }
    canvas
      ..drawPath(grooves, Paint()..color = ahead)
      ..drawPath(filled, Paint()..color = heard)
      ..restore();
  }

  @override
  bool shouldRepaint(_GroovesPainter old) => true;
}
