import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A sound as bars, for a voice message or, with [HyperSoundBars.recording],
/// for one that is being recorded.
///
/// It doesn't play or record: give it the [levels] and the position of your
/// player. With [onSeek] a press, a drag or the arrow keys move to another
/// place in the sound.
///
/// ```dart
/// HyperSoundBars(
///   levels: const [0.2, 0.7, 0.4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
///
/// {@category Display}
class HyperSoundBars extends StatelessWidget {
  /// A sound with [levels], played as far as [position].
  const HyperSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A recording with the loudness [level], from 0 to 1. A new bar is added ten
  /// times a second.
  const HyperSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is over its length, from 0 to 1. Any number of values.
  final List<double> levels;

  /// How much has been played.
  final Duration position;

  /// How long the sound is.
  final Duration duration;

  /// Called with the place to play from; null: it can't be changed.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, while recording.
  final double? level;

  /// The name for a screen reader; null says that it is a voice message or a
  /// recording, in the app's language.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.soundBarsStyle]: the bars that were played
  /// ([RawStyle.foregroundColor]) and the others ([RawStyle.backgroundColor]).
  final HyperStyle? style;

  Widget _bars(BuildContext context, RawSoundBarsDetails details) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).soundBarsStyle,
    ], details.states);
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BarsPainter(
                details,
                waiting: part.look.backgroundColor ?? part.colors.mark,
                heard: part.look.foregroundColor ?? part.accent,
                isRtl: part.direction == TextDirection.rtl,
              ),
            ),
          ),
          HyperPlotFocus(part: part, plot: Offset.zero & box.biggest),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = level;
    return now != null
        ? RawSoundBars.recording(
            level: now,
            semanticLabel: semanticLabel,
            builder: _bars,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            builder: _bars,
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.waiting,
    required this.heard,
    required this.isRtl,
  });

  final RawSoundBarsDetails details;
  final Color waiting;
  final Color heard;

  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    final each = size.width / count;
    final bars = Path();
    for (final (i, level) in details.bars.indexed) {
      final at = (i + 0.5 - details.shift) * each;
      bars.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(isRtl ? size.width - at : at, size.height / 2),
            width: 3,
            height: math.max(3, size.height * level),
          ),
          const Radius.circular(1.5),
        ),
      );
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawPath(bars, Paint()..color = waiting);
    final played = size.width * details.played;
    if (played > 0) {
      canvas
        ..save()
        ..clipRect(_span(size, 0, played))
        ..drawPath(bars, Paint()..color = heard)
        ..restore();
    }
    canvas.restore();
  }

  // From [start] to [end] along the line of reading.
  Rect _span(Size size, double start, double end) => isRtl
      ? Rect.fromLTRB(size.width - end, 0, size.width - start, size.height)
      : Rect.fromLTRB(start, 0, end, size.height);

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.details != details ||
      old.waiting != waiting ||
      old.heard != heard ||
      old.isRtl != isRtl;
}
