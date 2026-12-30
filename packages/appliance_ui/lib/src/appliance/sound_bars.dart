import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'shared/window.dart';
import 'theme.dart';

/// Sound as bars: a voice message, or a recording with
/// [ApplianceSoundBars.recording]. It doesn't play or record: give it the
/// [levels] and the [position] of your player, and put a play button and the
/// time beside it.
///
/// With [onSeek] a press, a drag or the arrow keys move to another place. A
/// screen reader reads the position and the length.
///
/// ```dart
/// ApplianceSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class ApplianceSoundBars extends StatelessWidget {
  /// The sound of [levels], played up to [position].
  const ApplianceSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A recording, as loud as [level], from 0 to 1. Ten times a second a bar
  /// comes in at the end.
  const ApplianceSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is over its length, each from 0 to 1. There can be any
  /// number.
  final List<double> levels;

  /// The position of the player.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the position to play from; null doesn't let the user move it.
  final ValueChanged<Duration>? onSeek;

  /// How loud the recording is now, from 0 to 1.
  final double? level;

  /// The name for a screen reader; null calls it a voice message or a
  /// recording, in the user's language.
  final String? semanticLabel;

  /// Its style, over [ApplianceThemeData.soundBarsStyle]. `foregroundColor` is
  /// for what was played, `sideColor` for what comes and `iconColor` for the
  /// newest bar of a recording.
  ///
  /// Doesn't use `side`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`. Also uses `iconColor`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final glass = layered.on(
      applianceWindowDecoration(
        theme,
        ApplianceSurfaceDecoration.well(
          c,
          fill: c.display,
          radius: theme.radiusWell,
        ),
      ),
      colors: c,
    );
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        ApplianceSurface(
          decoration: glass.copyWith(
            focus: details.states.contains(WidgetState.focused)
                ? c.focus
                : c.focus.withValues(alpha: 0),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _LevelsPainter(
              details,
              unlit: applianceDisplaySlot(c),
              heard: layered.foregroundColor ?? c.displaySignal,
              ahead: layered.sideColor ?? applianceDisplayFaint(c, .55),
              newest: level == null ? null : layered.iconColor ?? c.danger,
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

  static const double _pitch = 6;
  static const double _height = 44;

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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

class _LevelsPainter extends CustomPainter {
  const _LevelsPainter(
    this.details, {
    required this.unlit,
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color unlit;
  final Color heard;
  final Color ahead;

  /// The colour of the newest bar of a recording; null when it is played.
  final Color? newest;
  final bool rtl;

  /// The number of lights in a bar.
  static const _lamps = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    // The bars keep clear of the well's ends.
    const end = ApplianceSpacing.small;
    final long = math.max(0.0, size.width - 2 * end);
    final each = long / count;
    final tall = size.height - 2 * ApplianceSpacing.small;
    final step = tall / _lamps;
    double x(double along) => rtl ? size.width - end - along : end + along;
    final off = Path(), lit = Path(), pale = Path(), last = Path();
    for (final (i, level) in details.bars.indexed) {
      final along = (i - details.shift + .5) * each;
      final on = newest != null
          ? (i == count - 1 ? last : lit)
          : (i + .5) / count <= details.played
          ? lit
          : pale;
      final high = math.max(1, (level * _lamps).round());
      for (var lamp = 0; lamp < _lamps; lamp++) {
        (lamp < high ? on : off).addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(
                x(along),
                size.height - ApplianceSpacing.small - (lamp + .5) * step,
              ),
              width: each * .66,
              height: step * .62,
            ),
            const Radius.circular(.75),
          ),
        );
      }
    }
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(end / 2, 0, size.width - end / 2, size.height))
      ..drawPath(off, Paint()..color = unlit)
      ..drawPath(pale, Paint()..color = ahead)
      ..drawPath(lit, Paint()..color = heard);
    if (newest case final newest?) {
      canvas.drawPath(last, Paint()..color = newest);
    } else {
      final at = x(long * details.played);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(at, size.height / 2),
          width: 1.5,
          height: size.height - ApplianceSpacing.small,
        ),
        Paint()..color = heard,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LevelsPainter old) => true;
}
