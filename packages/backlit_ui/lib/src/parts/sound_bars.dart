import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';
import 'lit_ink.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([BacklitSoundBars.recording]). The bars are quiet, and ink as far
/// as they are heard. The light stands in the bars that are heard now, moves
/// on with them, and goes out when the sound stops; while recording it stands
/// in the newest ones.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// BacklitSoundBars(
///   levels: const [0.2, 0.7, 0.4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
///
/// {@category Display}
class BacklitSoundBars extends StatefulWidget {
  /// Sound of [levels], heard as far as [position].
  const BacklitSoundBars({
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
  const BacklitSoundBars.recording(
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

  /// Its look over [BacklitThemeData.soundBarsStyle]:
  /// [RawStyle.foregroundColor] the bars that are heard,
  /// [RawStyle.backgroundColor] those still to come, and its light
  /// ([RawStyle.slots]).
  final BacklitStyle? style;

  @override
  State<BacklitSoundBars> createState() => _BacklitSoundBarsState();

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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

class _BacklitSoundBarsState extends State<BacklitSoundBars> {
  // The sound goes on while its position moves; so long without a move and it
  // has stopped.
  static const Duration _rest = Duration(milliseconds: 450);

  Timer? _stops;
  bool _sounds = false;

  @override
  void didUpdateWidget(BacklitSoundBars old) {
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
    // Bars nobody can move through are not off: they play all the same.
    final part = BacklitPart(context, [
      widget.style,
      BacklitTheme.of(context).soundBarsStyle,
    ], details.states.difference(const {WidgetState.disabled}));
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
                      Color.lerp(c.open, c.value, 0.55)!,
                  heard: part.ink(c.ink),
                  inks: light > 0 ? backlitLitInks(part) : const [],
                  light: light * part.effects.light!.clamp(0.0, 1.0),
                  isRecording: widget.level != null,
                  isRtl: part.direction == TextDirection.rtl,
                ),
              ),
            ),
          ),
          BacklitPlotFocus(part: part, plot: Offset.zero & box.biggest),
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
        canvas
          ..saveLayer(span, Paint()..color = Color.fromRGBO(0, 0, 0, light))
          ..clipRect(span)
          ..drawPath(
            bars,
            Paint()..shader = backlitInkShader(inks, span.left, _back + _ahead),
          )
          // It fades out behind the sound, and in the bar or two before it.
          ..drawRect(
            span,
            Paint()
              ..blendMode = BlendMode.dstIn
              ..shader = ui.Gradient.linear(
                isRtl ? span.centerRight : span.centerLeft,
                isRtl ? span.centerLeft : span.centerRight,
                const [Color(0x00000000), Color(0xFF000000), Color(0xFF000000)],
                const [0, 0.55, 1],
              ),
          )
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
