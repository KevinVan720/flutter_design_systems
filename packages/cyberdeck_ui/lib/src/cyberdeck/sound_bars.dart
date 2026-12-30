import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'theme.dart';

/// Sound as bars: a voice message, or with [CyberdeckSoundBars.recording] one
/// that is being recorded.
///
/// It plays and records nothing itself: give it the [levels] and the
/// [position]. With [onSeek] it can be dragged, and the arrow keys move in it.
///
/// ```dart
/// CyberdeckSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class CyberdeckSoundBars extends StatelessWidget {
  /// The sound of [levels], played as far as [position].
  const CyberdeckSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is being recorded, which has the loudness [level] now. A new
  /// bar appears ten times a second.
  const CyberdeckSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is along its length, from 0 to 1.
  final List<double> levels;

  /// How far it has been played.
  final Duration position;

  /// How long it is.
  final Duration duration;

  /// Called with the place somebody chose; null: it can't be moved.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, while it is being recorded.
  final double? level;

  /// The name for a screen reader; null says that it is a voice message or a
  /// recording, in the app's language.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.soundBarsStyle]: `foregroundColor` is
  /// for what was played, `backgroundColor` for the rest, and `iconColor` for
  /// the current place and the newest bar. Uses only `backgroundColor`,
  /// `foregroundColor` and `iconColor`.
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
