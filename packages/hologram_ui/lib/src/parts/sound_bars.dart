import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'common.dart';
import 'light_paint.dart';

/// Sound as bars, for a voice message to play or one that is being recorded.
///
/// It doesn't play or record: give it the [levels] and the position of your
/// player, with a play button and the time beside it. With [onSeek] a tap, a
/// drag, the arrow keys (one second) and Page Up and Page Down (five seconds)
/// move the position.
///
/// ```dart
/// HologramSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class HologramSoundBars extends StatelessWidget {
  /// A sound with [levels], played up to [position].
  const HologramSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is being recorded, at the current [level] from 0 to 1. A new
  /// bar comes in at the end ten times a second.
  const HologramSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is over its length, each from 0 to 1.
  final List<double> levels;

  /// The position of the player.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the new position; null doesn't let it be changed.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, while recording.
  final double? level;

  /// The name for a screen reader; null uses "Voice message" or "Recording" in
  /// the user's language.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.soundBarsStyle].
  ///
  /// Uses only `backgroundColor` for the played bars, `sideColor` for the
  /// others and the line in the middle, and effects.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final own = hologramOwnEffects(theme, [style, theme.soundBarsStyle], build);
    if (own != null) return own;
    final direction = Directionality.of(context);
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        HologramLightPaint(
          painter: (canvas, rect, pen) => _paintSignal(
            canvas,
            rect,
            pen,
            details,
            heard: layered.backgroundColor ?? c.light,
            ahead: layered.sideColor ?? c.inkMuted,
            focus: c.light,
            corner: theme.controlRadius,
            direction: direction,
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 6,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 6,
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}

void _paintSignal(
  Canvas canvas,
  Rect rect,
  HologramPen pen,
  RawSoundBarsDetails details, {
  required Color heard,
  required Color ahead,
  required Color focus,
  required double corner,
  required TextDirection direction,
}) {
  final count = details.bars.length;
  if (count == 0) return;
  final each = rect.width / count;
  final rtl = direction == TextDirection.rtl;
  final past = Path();
  final next = Path();
  for (final (i, level) in details.bars.indexed) {
    final along = (i + .5 - details.shift) * each;
    final x = rtl ? rect.right - along : rect.left + along;
    final half = math.max(1.0, (rect.height / 2 - 2) * level);
    (details.played * count - i >= .5 ? past : next)
      ..moveTo(x, rect.center.dy - half)
      ..lineTo(x, rect.center.dy + half);
  }
  final split = rect.width * details.played.clamp(0.0, 1.0);
  Path middle(double from, double to) => Path()
    ..moveTo(rtl ? rect.right - from : rect.left + from, rect.center.dy)
    ..lineTo(rtl ? rect.right - to : rect.left + to, rect.center.dy);
  canvas
    ..save()
    ..clipRect(rect.inflate(4));
  Paint quiet(double wide) => Paint()
    ..color = ahead.withValues(alpha: ahead.a * .8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = wide
    ..strokeCap = StrokeCap.round;
  if (split < rect.width) {
    canvas.drawPath(middle(split, rect.width), quiet(1));
  }
  canvas.drawPath(next, quiet(2));
  if (split > 0) {
    pen.line(canvas, middle(0, split), heard, width: 1, strength: .8);
  }
  pen.line(canvas, past, heard, width: 2.25);
  canvas.restore();
  if (details.states.contains(WidgetState.focused)) {
    pen.line(
      canvas,
      Path()..addRRect(
        RRect.fromRectAndRadius(rect.inflate(6), Radius.circular(corner)),
      ),
      focus,
      width: 2,
    );
  }
}
