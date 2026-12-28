import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([WeSoundBars.recording]). The bars are grey, and green as far as
/// they are heard.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// WeSoundBars(
///   levels: const [0.2, 0.7, 0.4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
///
/// {@category Display}
class WeSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const WeSoundBars({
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
  const WeSoundBars.recording(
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

  /// Its look over [WeThemeData.soundBarsStyle]:
  /// [RawStyle.foregroundColor] the bars that are heard,
  /// [RawStyle.backgroundColor] those still to come.
  final WeStyle? style;

  Widget _bars(BuildContext context, RawSoundBarsDetails details) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).soundBarsStyle,
      // One that only shows where it is is not off.
    ], details.states.difference(const {WidgetState.disabled}));
    final c = part.colors;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BarsPainter(
                details,
                waiting: part.look.backgroundColor ?? c.inkOff,
                heard: part.ink(c.accent),
                isRtl: part.direction == TextDirection.rtl,
              ),
            ),
          ),
          WePlotFocus(part: part, plot: Offset.zero & box.biggest),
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
      ..add(IntProperty('levels', levels.length))
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(ObjectFlagProperty<ValueChanged<Duration>?>.has('onSeek', onSeek))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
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
            width: 2,
            height: math.max(2, size.height * level),
          ),
          const Radius.circular(1),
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
