import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/corners.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([ClaySoundBars.recording]). Slots pressed into the page; a peg
/// swells up
/// in each as it is heard.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// ClaySoundBars(levels: const [.2, .7, .4], position: const Duration(seconds:
/// 4), duration: const Duration(seconds: 21))
/// ```
class ClaySoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const ClaySoundBars({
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
  const ClaySoundBars.recording(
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

  /// This part's style, over [ClayThemeData.soundBarsStyle]: `backgroundColor`
  /// the pegs, `sideColor` the slots.
  ///
  /// Reads only `backgroundColor` and `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.soundBarsStyle], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            colors: c,
            peg: own.backgroundColor ?? c.accent,
            slot: own.sideColor ?? c.track,
            corner: clayCornerBetween(theme, 14),
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 9,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 9,
            height: 40,
            builder: paint,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('levels', levels.length))
      ..add(ObjectFlagProperty<ValueChanged<Duration>?>.has('onSeek', onSeek))
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.colors,
    required this.peg,
    required this.slot,
    required this.corner,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final ClayColors colors;
  final Color peg;
  final Color slot;
  final double corner;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final count = details.bars.length;
    final each = size.width / count;
    final light = Paint()
      ..color = colors.light.withValues(alpha: colors.light.a * .5);
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      final centre = Offset(rtl ? size.width - at : at, size.height / 2);
      final height = math.max(6.0, (size.height - 2) * level);
      RRect bar(double width, double height) => RRect.fromRectAndRadius(
        Rect.fromCenter(center: centre, width: width, height: height),
        Radius.circular(width / 2),
      );
      // A slot, its lower lip lit.
      canvas
        ..drawRRect(bar(6, height).shift(const Offset(0, 1)), light)
        ..drawRRect(bar(6, height), Paint()..color = slot);
      // How far its peg has come up.
      final up = Curves.easeOut.transform(
        (details.played * count - i).clamp(0.0, 1.0),
      );
      if (up <= 0) continue;
      final body = bar(6 * (.4 + .6 * up), height * (.6 + .4 * up));
      canvas
        ..drawRRect(body, Paint()..color = peg)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              body.left + 1,
              body.top + 1.5,
              math.max(1, body.width / 3),
              math.max(0, body.height - 4),
            ),
            const Radius.circular(1),
          ),
          light,
        );
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(whole.inflate(4), Radius.circular(corner)),
        Paint()
          ..color = colors.focus
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
