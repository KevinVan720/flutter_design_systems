import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'glass.dart';
import 'ring.dart';
import 'tones.dart';

// What is still to be heard: the page's third ink.
const _ahead = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);
const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFE9152D),
);

/// Sound as bars: a voice message to play and move through, or one being recorded ([GlassSoundBars.recording]).
///
/// ```dart
/// GlassSoundBars(levels: levels, position: player.position, duration: message.length, onSeek: player.seek)
/// ```
///
/// What has been heard is in the accent, what is still to come in the third ink. It plays and records nothing itself: put the button that does and the time
/// beside it. With [onSeek] a press or a drag, the arrow keys (a second) and the page keys (five) move through it; a screen reader hears the time and
/// the length. Right to left it runs from the right. It has no glass, being content.
class GlassSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const GlassSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.height = 32,
    this.color,
    this.aheadColor,
    this.semanticLabel,
    this.brightness,
  }) : level = null;

  /// Sound coming in now, at [level]: a red bar comes in at the end ten times a second and the others move over.
  const GlassSoundBars.recording({
    super.key,
    required double this.level,
    this.height = 32,
    this.color,
    this.semanticLabel,
    this.brightness,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null,
       aheadColor = null;

  /// How loud it is through its length, each from 0 to 1, as many as there are.
  final List<double> levels;

  /// How loud it is now, while recording.
  final double? level;

  /// Where the player stands.
  final Duration position;

  /// The whole length.
  final Duration duration;

  /// Told where to play from; it can't be moved through when null.
  final ValueChanged<Duration>? onSeek;

  /// How high the loudest bar is.
  final double height;

  /// The bars heard; the accent when null, and red while recording.
  final Color? color;

  /// The bars still to come; the third ink when null. On a bubble of a conversation give it a paler tone of its words.
  final Color? aheadColor;

  /// What a screen reader calls it; a voice message or a recording, in the app's language, when null.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  // A bar with the room after it.
  static const _each = 5.0;

  @override
  Widget build(BuildContext context) {
    final level = this.level;
    Widget bars(BuildContext context, RawSoundBarsDetails details) =>
        TonesChange(
          brightness: brightness,
          builder: (context, dark, strong) => Ring.along(
            shown: details.states.contains(WidgetState.focused),
            // Round the bars, two points off them, on a touch screen as well.
            outline: (size, {required round}) =>
                const GlassShape.rounded(8)
                    .path((Offset.zero & size).inflate(round ? 2 : 6)),
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: _BarsPainter(
                  details,
                  heard:
                      color ??
                      (level == null
                          ? accentTone(context, dark, strong)
                          : _red.at(dark, strong)),
                  ahead: level == null
                      ? aheadColor ?? _ahead.at(dark, strong)
                      : null,
                  rtl: Directionality.of(context) == TextDirection.rtl,
                ),
              ),
            ),
          ),
        );
    return level == null
        ? RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: _each,
            height: height,
            builder: bars,
          )
        : RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: _each,
            height: height,
            builder: bars,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('levels', levels.length))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(DiagnosticsProperty('position', position))
      ..add(DiagnosticsProperty('duration', duration))
      ..add(ObjectFlagProperty.has('onSeek', onSeek))
      ..add(DoubleProperty('height', height, defaultValue: 32.0))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(ColorProperty('aheadColor', aheadColor, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(EnumProperty('brightness', brightness, defaultValue: null));
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  // Null while recording: every bar has been heard.
  final Color? ahead;
  final bool rtl;

  // A silent bar is a dot as wide as the others.
  static const _wide = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final each = size.width / details.bars.length, bars = Path();
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      bars.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rtl ? size.width - at : at, size.height / 2),
            width: _wide,
            height: math.max(_wide, size.height * level),
          ),
          const Radius.circular(_wide / 2),
        ),
      );
    }
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final ahead = this.ahead;
    if (ahead == null) {
      canvas.drawPath(bars, Paint()..color = heard);
    } else {
      final far = size.width * (rtl ? 1 - details.played : details.played),
          left = Rect.fromLTRB(0, 0, far, size.height),
          right = Rect.fromLTRB(far, 0, size.width, size.height);
      for (final (part, color) in [
        (rtl ? right : left, heard),
        (rtl ? left : right, ahead),
      ]) {
        canvas
          ..save()
          ..clipRect(part)
          ..drawPath(bars, Paint()..color = color)
          ..restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
