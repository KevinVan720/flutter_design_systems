import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A sound shown as bars, such as a voice message, or with
/// [AntSoundBars.recording] one that is being recorded.
///
/// It doesn't play or record: give it the [levels] and the [position] of your
/// player. With [onSeek] a press, a drag or the arrow keys choose another
/// position.
///
/// ```dart
/// AntSoundBars(
///   levels: const [0.2, 0.7, 0.4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
///
/// {@category Display}
class AntSoundBars extends StatelessWidget {
  /// The bars of a sound with [levels].
  const AntSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// The bars of a sound that is being recorded, with the current [level].
  const AntSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is, from its start to its end, each from 0 to 1. Any
  /// number of values fits.
  final List<double> levels;

  /// The current position of the player.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the new position; null means it can't be changed.
  final ValueChanged<Duration>? onSeek;

  /// How loud the sound is now, from 0 to 1.
  final double? level;

  /// The name for a screen reader; "Voice message" or "Recording" in the app's
  /// language when null.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.soundBarsStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the bars that were played, and
  /// `backgroundColor`, that of the others.
  final AntStyle? style;

  Widget _bars(BuildContext context, RawSoundBarsDetails details) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).soundBarsStyle,
    ], details.states);
    final c = part.colors;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BarsPainter(
                details,
                waiting:
                    part.look.backgroundColor ??
                    (part.isMobile ? c.textQuaternary : c.fill),
                heard: part.ink(c.primary.base),
                isRtl: part.direction == TextDirection.rtl,
              ),
            ),
          ),
          AntPlotFocus(part: part, plot: Offset.zero & box.biggest),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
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
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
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
