import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([CyberdeckSoundBars.recording]). A signal of thin ticks round a
/// middle line, lit as far as it is heard, with a needle where the player
/// stands; while it records, the newest tick stands in the marking colour. It
/// plays and records nothing itself: give it the [levels] and where the player
/// stands, and put the play button and the time beside it. A press, a drag, the
/// arrow keys (a second) and the page keys (five) move through it when [onSeek]
/// is given; a screen reader hears the time and the length.
///
/// ```dart
/// CyberdeckSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class CyberdeckSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const CyberdeckSoundBars({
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
  const CyberdeckSoundBars.recording(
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

  /// This part's style, over [CyberdeckThemeData.soundBarsStyle]: `foreground`
  /// what is heard, `fill` what is still to come, `iconColor` the needle and
  /// the newest tick of a recording.
  ///
  /// Reads only `fill`, `foreground` and `iconColor`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final border = cyberdeckBorder(theme, RawCorner.extraSmall);
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CyberdeckPips(
          shown: details.states.contains(WidgetState.focused),
          color: c.focus,
          border: border,
          spec: const CyberdeckPipSpec.cut(4),
          child: CustomPaint(
            size: Size.infinite,
            painter: _SignalPainter(
              details,
              heard:
                  layered.foregroundColor ??
                  (c.brightness == Brightness.dark ? c.fill : c.fillEdge),
              ahead: layered.backgroundColor ?? c.textFaint,
              needle: layered.iconColor ?? c.mark,
              line: c.rule,
              width: theme.stroke,
              isRecording: level != null,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: _pitch,
            height: _height,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: _pitch,
            height: _height,
            builder: paint,
          );
  }

  static const double _pitch = CyberdeckSpacing.grid;
  static const double _height = 40;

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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

class _SignalPainter extends CustomPainter {
  const _SignalPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.needle,
    required this.line,
    required this.width,
    required this.isRecording,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color ahead;
  final Color needle;
  final Color line;
  final double width;
  final bool isRecording;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    final each = size.width / count;
    final middle = size.height / 2;
    final tall = middle - CyberdeckSpacing.tight;
    double x(double along) => rtl ? size.width - along : along;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawLine(
        Offset(0, middle),
        Offset(size.width, middle),
        Paint()
          ..strokeWidth = width
          ..color = line,
      );
    for (final (i, level) in details.bars.indexed) {
      final along = (i - details.shift + .5) * each;
      final isNewest = isRecording && i == count - 1;
      final reach = math.max(1.0, tall * level);
      canvas.drawLine(
        Offset(x(along), middle - reach),
        Offset(x(along), middle + reach),
        Paint()
          ..strokeWidth = math.max(1.5, each * .5)
          ..color = isNewest
              ? needle
              : isRecording || (i + .5) / count <= details.played
              ? heard
              : ahead,
      );
    }
    canvas.restore();
    if (isRecording) return;
    // Where the player stands: the ruler's needle.
    final at = x(size.width * details.played);
    final ink = Paint()
      ..strokeWidth = math.max(1.5, width * 1.5)
      ..color = needle;
    canvas.drawLine(Offset(at, 0), Offset(at, size.height), ink);
    paintCyberdeckDiamond(canvas, Offset(at, 0), 4, ink);
  }

  @override
  bool shouldRepaint(_SignalPainter old) => true;
}
