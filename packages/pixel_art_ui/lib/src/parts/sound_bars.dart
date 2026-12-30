import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Sound shown as bars, for a voice message to play or one being recorded. The
/// part that was played is lit.
///
/// It plays and records nothing itself. Give it the [levels] and the player's
/// position, and put a play button and the time beside it. With [onSeek], a
/// press, a drag, the arrow keys (one second) and the page keys (five) move
/// through the sound. A screen reader says the position and the length.
///
/// ```dart
/// PixelSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class PixelSoundBars extends StatelessWidget {
  /// The bars of a sound with [levels].
  const PixelSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// The bars of a sound that is being recorded, with the current [level].
  const PixelSoundBars.recording(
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

  /// Its style, over [PixelThemeData.soundBarsStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.soundBarsStyle], const {});
    final level = this.level;
    final grid = PixelGrid.of(context);
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        PixelPaint(
          painter: (canvas) => _paintMeter(
            canvas,
            details,
            heard: look.ramp(c.fill),
            ahead: look.outline(c.textMuted),
            newest: level == null ? null : c.danger,
            focus: c.focus,
          ),
          child: const SizedBox.expand(),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: grid.art(4),
            height: grid.art(28),
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: grid.art(4),
            height: grid.art(28),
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
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

void _paintMeter(
  PixelCanvas canvas,
  RawSoundBarsDetails details, {
  required PixelRamp heard,
  required Color ahead,
  required PixelRamp? newest,
  required Color focus,
}) {
  final count = details.bars.length;
  if (count == 0) return;
  // Room for the focus ring round the meter.
  const inset = 2;
  final blocks = (canvas.height - 2 * inset + 1) ~/ 3;
  final foot = canvas.height - inset;
  final slide = (details.shift * 4).floor();
  final u = canvas.grid.unit;
  canvas.canvas
    ..save()
    ..clipRect(
      Rect.fromLTWH(
        canvas.origin.dx,
        canvas.origin.dy,
        canvas.width * u,
        canvas.height * u,
      ),
      doAntiAlias: false,
    );
  for (final (i, level) in details.bars.indexed) {
    final x = i * 4 - slide;
    final past = details.played * count - i >= .5;
    final ramp = newest != null && i == count - 1 ? newest : heard;
    for (
      var block = 0;
      block < math.max(1, (level * blocks).round());
      block++
    ) {
      final y = foot - 2 - 3 * block;
      if (past) {
        canvas
          ..startRect(x, y, 3, 2, ramp.face)
          ..startRect(x, y, 3, 1, ramp.light);
      } else {
        canvas.startRect(x, y + 1, 3, 1, ahead);
      }
    }
  }
  canvas.canvas.restore();
  if (details.states.contains(WidgetState.focused)) {
    canvas.runs(
      PixelShape.box(
        canvas.width,
        canvas.height,
        PixelCorners.medium,
      ).outline(),
      focus,
    );
  }
}
