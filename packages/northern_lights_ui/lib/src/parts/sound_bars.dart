import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';
import 'lit_ink.dart';

/// A sound as bars, for a voice message or, with [AuroraSoundBars.recording],
/// for one that is being recorded.
///
/// It doesn't play or record: give it the [levels] and the [position] of your
/// player. With [onSeek] a press, a drag or the arrow keys move to another
/// place in the sound.
///
/// ```dart
/// AuroraSoundBars(
///   levels: const [0.2, 0.7, 0.4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
///
/// {@category Display}
class AuroraSoundBars extends StatefulWidget {
  /// A sound with [levels], played as far as [position].
  const AuroraSoundBars({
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
  const AuroraSoundBars.recording(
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

  /// Its style, over [AuroraThemeData.soundBarsStyle]: the bars that were
  /// played ([RawStyle.foregroundColor]), the others
  /// ([RawStyle.backgroundColor]) and the light ([RawStyle.slots]).
  final AuroraStyle? style;

  @override
  State<AuroraSoundBars> createState() => _AuroraSoundBarsState();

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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraSoundBarsState extends State<AuroraSoundBars> {
  // The sound goes on while its position moves; so long without a move and it
  // has stopped.
  static const Duration _rest = Duration(milliseconds: 450);

  Timer? _stops;
  bool _sounds = false;

  @override
  void didUpdateWidget(AuroraSoundBars old) {
    super.didUpdateWidget(old);
    if (widget.level != null) {
      _stops?.cancel();
      _sounds = false;
    } else if (old.level == null && widget.position != old.position) {
      _sounds = widget.position < widget.duration;
      _stops?.cancel();
      _stops = _sounds
          ? Timer(_rest, () => setState(() => _sounds = false))
          : null;
    }
  }

  @override
  void dispose() {
    _stops?.cancel();
    super.dispose();
  }

  Widget _bars(BuildContext context, RawSoundBarsDetails details) {
    final part = AuroraPart(context, [
      widget.style,
      AuroraTheme.of(context).soundBarsStyle,
    ], details.states);
    final c = part.colors;
    final lit = !part.isPlain && (_sounds || widget.level != null);
    return LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: lit ? 1 : 0),
              duration: RawMotionScope.of(context) == RawMotionMode.off
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              builder: (context, light, _) => CustomPaint(
                painter: _BarsPainter(
                  details,
                  waiting:
                      part.look.backgroundColor ??
                      Color.lerp(c.track, c.value, 0.55)!,
                  heard: part.ink(c.ink),
                  inks: light > 0 ? auroraLitInks(part) : const [],
                  light: light * part.effects.light!.clamp(0.0, 1.0),
                  isRecording: widget.level != null,
                  isRtl: part.direction == TextDirection.rtl,
                ),
              ),
            ),
          ),
          AuroraPlotFocus(part: part, plot: Offset.zero & box.biggest),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: widget.semanticLabel,
            builder: _bars,
          )
        : RawSoundBars(
            levels: widget.levels,
            position: widget.position,
            duration: widget.duration,
            onSeek: widget.onSeek,
            semanticLabel: widget.semanticLabel,
            builder: _bars,
          );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.waiting,
    required this.heard,
    required this.inks,
    required this.light,
    required this.isRecording,
    required this.isRtl,
  });

  final RawSoundBarsDetails details;
  final Color waiting;
  final Color heard;

  // The colours of the light, and how much of it stands in the bars.
  final List<Color> inks;
  final double light;

  final bool isRecording;
  final bool isRtl;

  // How far the light reaches back from the sound, and ahead of it.
  static const double _back = 46;
  static const double _ahead = 10;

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
    if (light > 0) {
      final from = math.max(0.0, played - _back);
      final to = math.min(size.width, played + (isRecording ? 0 : _ahead));
      final span = _span(size, from, to);
      if (!span.isEmpty) {
        // The canvas moves and not the gradients, which a browser would keep once
        // for every place.
        final box = Offset.zero & span.size;
        canvas
          ..save()
          ..translate(span.left, 0)
          ..saveLayer(box, Paint()..color = Color.fromRGBO(0, 0, 0, light))
          ..clipRect(box)
          ..drawPath(
            bars.shift(Offset(-span.left, 0)),
            Paint()..shader = auroraInkShader(inks, 0, _back + _ahead),
          )
          // It fades out behind the sound, and in the bar or two before it.
          ..scale(box.width, 1)
          ..drawRect(
            Rect.fromLTWH(0, 0, 1, box.height),
            Paint()
              ..blendMode = BlendMode.dstIn
              ..shader = RawGradient.linear(
                Offset(isRtl ? 1 : 0, 0),
                Offset(isRtl ? 0 : 1, 0),
                const [Color(0x00000000), Color(0xFF000000), Color(0xFF000000)],
                const [0, 0.55, 1],
              ),
          )
          ..restore()
          ..restore();
      }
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
      old.light != light ||
      old.isRtl != isRtl ||
      !listEquals(old.inks, inks);
}
