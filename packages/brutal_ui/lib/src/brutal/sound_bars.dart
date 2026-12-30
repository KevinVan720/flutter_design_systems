import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'options.dart';
import 'theme.dart';

/// Sound as bars: a voice message, or one that is being recorded
/// ([BrutalSoundBars.recording]).
///
/// It plays and records nothing itself. Give it the [levels] and the [position]
/// of your player. With [onSeek], a tap, a drag or the arrow keys change the
/// position.
///
/// ```dart
/// BrutalSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class BrutalSoundBars extends StatelessWidget {
  /// A sound with these [levels], heard up to [position].
  const BrutalSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is being recorded, with the current [level], 0 to 1. Ten
  /// times a second a new bar appears at the end, and the others move on.
  const BrutalSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// The loudness from the start to the end, 0 to 1, with as many values as you
  /// like.
  final List<double> levels;

  /// The position of the player.
  final Duration position;

  /// The length.
  final Duration duration;

  /// Called with a new position; null when it can't be changed.
  final ValueChanged<Duration>? onSeek;

  /// The current loudness while recording.
  final double? level;

  /// The name for a screen reader; null uses "Voice message" or "Recording" in
  /// the user's language.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.soundBarsStyle].
  ///
  /// Uses only `foregroundColor` for the bars and `backgroundColor` for the one
  /// that is heard.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.soundBarsStyle], const {});
    final level = this.level;
    final rule = theme.borderWidth > 0
        ? theme.borderWidth
        : BrutalMetrics.borderWidth;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            ink: own.foregroundColor ?? theme.ruleColor,
            now: own.backgroundColor ?? c.signal,
            rule: rule,
            isRecording: level != null,
            focus: theme.focusStyle,
            focusColor: theme.focusColor,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: rule * 4,
            height: _height,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: rule * 4,
            height: _height,
            builder: paint,
          );
  }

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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.ink,
    required this.now,
    required this.rule,
    required this.isRecording,
    required this.focus,
    required this.focusColor,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color ink;
  final Color now;
  final double rule;
  final bool isRecording;
  final BrutalFocusStyle focus;
  final Color focusColor;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final count = details.bars.length;
    final each = size.width / count;
    final focused = details.states.contains(WidgetState.focused);
    // Under the keyboard the line they stand on is the focus bar.
    final line = focused && focus.form == BrutalFocusForm.bar
        ? math.max(rule, focus.width) + rule
        : rule;
    final foot = size.height - line;
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final heard = (details.played * count - i).clamp(0.0, 1.0);
      final isNow = isRecording
          ? i == count - 1
          : heard > 0 && details.played * count - i <= 1 && details.played < 1;
      // From a rule to a block, filling the room it has but for a rule.
      final width = rule + (each - 2 * rule) * heard;
      final height = math.max(rule * 2, (foot - rule) * level);
      final start = (i - details.shift) * each;
      canvas.drawRect(
        Rect.fromLTWH(
          rtl ? size.width - start - width : start,
          foot - height,
          width,
          height,
        ),
        Paint()..color = isNow ? now : ink,
      );
    }
    canvas
      ..drawRect(
        Rect.fromLTRB(0, foot, size.width, size.height),
        Paint()..color = line > rule ? focusColor : ink,
      )
      ..restore();
    if (focused && focus.form == BrutalFocusForm.outline) {
      canvas.drawRect(
        whole.inflate(focus.gap + focus.width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = focus.width
          ..color = focusColor,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
