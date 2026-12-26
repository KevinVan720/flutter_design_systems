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

/// Sound as bars: a voice message to play and move through, or one being
/// recorded. A level meter: columns of blocks, full as far as they were heard
/// and thin after that; the newest column of a recording is red. It plays and
/// records nothing itself: give it the [levels] and where the player stands,
/// and put the play button and the time beside it. A press, a drag, the arrow
/// keys (a second) and the page keys (five) move through it when [onSeek] is
/// given; a screen reader hears the time and the length.
///
/// ```dart
/// PixelSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class PixelSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const PixelSoundBars({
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
  const PixelSoundBars.recording(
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

  /// This part's style, over [PixelThemeData.soundBarsStyle]:
  /// [PixelRampStyle.asStyle] or `fill` the blocks that were heard,
  /// `edge` the others.
  ///
  /// Reads only `fill` and `edge`.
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
