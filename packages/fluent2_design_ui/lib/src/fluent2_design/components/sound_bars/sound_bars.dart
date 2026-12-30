import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A voice message as bars, or a recording with [Fluent2SoundBars.recording].
/// It only shows the sound: playing, recording and the play button are up to
/// the app.
///
/// ```dart
/// Fluent2SoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
class Fluent2SoundBars extends StatelessWidget {
  /// A sound with [levels], played up to [position].
  const Fluent2SoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A recording that is [level] loud now, from 0 to 1.
  const Fluent2SoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is from start to end, each from 0 to 1.
  final List<double> levels;

  /// How far it has been played.
  final Duration position;

  /// How long the sound is.
  final Duration duration;

  /// Called with the new position when the user moves it; null doesn't allow
  /// that.
  final ValueChanged<Duration>? onSeek;

  /// How loud the recording is now, from 0 to 1; null for a sound to play.
  final double? level;

  /// The name for a screen reader; "Voice message" or "Recording" in the app's
  /// language when null.
  final String? semanticLabel;

  /// Its style, over [Fluent2ComponentThemes.soundBars].
  ///
  /// Uses only `fill`, for the played part, and `edge`, for the rest.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final own = RawStyleOf([
      style,
      context.fluent2Theme.components.soundBars,
    ], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            heard: own.backgroundColor ?? t.colors.compoundBrandBackground,
            rest: own.sideColor ?? t.colors.neutralStrokeAccessible,
            focusOuter: t.colors.strokeFocus2,
            focusInner: t.colors.strokeFocus1,
            radius: t.radiusMedium,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 6,
            height: 32,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 6,
            height: 32,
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.focusOuter,
    required this.focusInner,
    required this.radius,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color rest;
  final Color focusOuter;
  final Color focusInner;
  final double radius;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final count = details.bars.length;
    final each = size.width / count;
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      final bar = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(rtl ? size.width - at : at, size.height / 2),
          width: 3,
          height: math.max(3, size.height * level),
        ),
        const Radius.circular(1.5),
      );
      final share = (details.played * count - i).clamp(0.0, 1.0);
      canvas.drawRRect(bar, Paint()..color = Color.lerp(rest, heard, share)!);
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      final ring = Paint()..style = PaintingStyle.stroke;
      RRect round(double by) =>
          RRect.fromRectAndRadius(whole.inflate(by), Radius.circular(radius));
      canvas
        ..drawRRect(
          round(1.5),
          ring
            ..color = focusInner
            ..strokeWidth = 1,
        )
        ..drawRRect(
          round(3),
          ring
            ..color = focusOuter
            ..strokeWidth = 2,
        );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
