import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'options.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([BrutalSoundBars.recording]). Thin rules stand on a line, and each
/// turns into a solid block as it is heard, the one heard now in the signal
/// colour. It plays and records nothing itself: give it the [levels] and where
/// the player stands, and put the play button and the time beside it. A press,
/// a drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// BrutalSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class BrutalSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const BrutalSoundBars({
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
  const BrutalSoundBars.recording(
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

  /// This part's style, over [BrutalThemeData.soundBarsStyle]: `foreground` the
  /// bars and their line, `fill` the one heard now.
  ///
  /// Reads only `foreground` and `fill`.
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
