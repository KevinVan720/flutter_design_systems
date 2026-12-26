import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'paint.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded. A skyline of flat-topped bars on one line, brass as far as they
/// are heard and only their outline after that. It plays and records nothing
/// itself: give it the [levels] and where the player stands, and put the play
/// button and the time beside it. A press, a drag, the arrow keys (a second)
/// and the page keys (five) move through it when [onSeek] is given; a screen
/// reader hears the time and the length.
///
/// ```dart
/// LacquerSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class LacquerSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const LacquerSoundBars({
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
  const LacquerSoundBars.recording(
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

  /// This part's style, over [LacquerThemeData.soundBarsStyle]: `fill` the bars
  /// that were heard, `edge` the line of the others.
  ///
  /// Reads only `fill` and `edge`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _SkylinePainter(
            details,
            colors: c,
            metal: layered.backgroundColor,
            line: layered.sideColor ?? c.lineStrong,
            stroke: theme.stroke,
            direction: Directionality.of(context),
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 8,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 8,
            height: 40,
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
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _SkylinePainter extends CustomPainter {
  const _SkylinePainter(
    this.details, {
    required this.colors,
    required this.metal,
    required this.line,
    required this.stroke,
    required this.direction,
  });

  final RawSoundBarsDetails details;
  final LacquerColors colors;
  final Color? metal;
  final Color line;
  final double stroke;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    final whole = Offset.zero & size;
    final each = size.width / count;
    final foot = size.height - stroke;
    final heard = Paint();
    if (metal case final metal?) {
      heard.color = metal;
    } else {
      heard.shader = lacquerBrassShader(colors, whole);
    }
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = line;
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final along = (i + .5 - details.shift) * each;
      final x = direction == TextDirection.rtl ? size.width - along : along;
      final tall = math.max(3.0, (size.height - 2) * level);
      final bar = Rect.fromLTRB(
        x - each * .34,
        foot - tall,
        x + each * .34,
        foot,
      );
      final over = (details.played * count - i).clamp(0.0, 1.0);
      if (over < 1) canvas.drawRect(bar.deflate(.5), outline);
      if (over > 0) {
        final wide = bar.width * over;
        canvas.drawRect(
          direction == TextDirection.rtl
              ? Rect.fromLTRB(bar.right - wide, bar.top, bar.right, bar.bottom)
              : Rect.fromLTRB(bar.left, bar.top, bar.left + wide, bar.bottom),
          heard,
        );
      }
    }
    canvas
      ..drawLine(
        Offset(0, size.height - stroke / 2),
        Offset(size.width, size.height - stroke / 2),
        outline..strokeWidth = stroke,
      )
      ..restore();
    if (details.states.contains(WidgetState.focused)) {
      lacquerPaintEndLines(
        canvas,
        whole.inflate(4),
        colors.accent,
        1,
        inset: 0,
        reach: .7,
      );
    }
  }

  @override
  bool shouldRepaint(_SkylinePainter old) => true;
}
