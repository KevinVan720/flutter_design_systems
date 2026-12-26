import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'frames.dart';
import 'helpers/inner_shade.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded. Each bar is a groove, and the accent fills them as far as they are
/// heard. It plays and records nothing itself: give it the [levels] and where
/// the player stands, and put the play button and the time beside it. A press,
/// a drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// NeumorphicSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class NeumorphicSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const NeumorphicSoundBars({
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
  const NeumorphicSoundBars.recording(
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

  /// This part's style, over [NeumorphicThemeData.soundBarsStyle]: `fill` the
  /// bars that were heard, `edge` the others.
  ///
  /// Reads only `fill` and `edge`.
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
