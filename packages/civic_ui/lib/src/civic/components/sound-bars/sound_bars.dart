import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/paint.dart' show CivicMetrics;
import '../../theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([CivicSoundBars.recording]). Square bars
/// with a hard outline, full as far as they were heard.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// CivicSoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
class CivicSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const CivicSoundBars({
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
  const CivicSoundBars.recording(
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

  /// This part's style, over [CivicThemeData.soundBarsStyle]: `backgroundColor` what was
  /// heard, `sideColor` the rest.
  ///
  /// Reads only `backgroundColor` and `sideColor`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final own = RawStyleOf([
      style,
      context.civicTheme.soundBarsStyle,
    ], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            heard: own.backgroundColor ?? t.action,
            rest: own.sideColor ?? t.border,
            focus: t.focus,
            focusBar: t.focusBar,
            onFocus: t.onFocus,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 10,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 10,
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.focus,
    required this.focusBar,
    required this.onFocus,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color rest;
  final Color focus;
  final Color focusBar;
  final Color onFocus;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final focused = details.states.contains(WidgetState.focused);
    // Civic's focus: its yellow behind the bars and a thick rule under them.
    if (focused) {
      final band = whole.inflate(CivicSpacing.s4);
      canvas
        ..drawRect(band, Paint()..color = focus)
        ..drawRect(
          Rect.fromLTRB(
            band.left,
            band.bottom,
            band.right,
            band.bottom + CivicMetrics.bar,
          ),
          Paint()..color = focusBar,
        );
    }
    final count = details.bars.length;
    final each = size.width / count;
    canvas
      ..save()
      ..clipRect(whole);
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    for (final (i, level) in details.bars.indexed) {
      final bar = Rect.fromCenter(
        center: Offset((i + .5 - details.shift) * each, size.height / 2),
        width: 7,
        height: math.max(7, size.height * level),
      );
      final share = (details.played * count - i).clamp(0.0, 1.0);
      canvas
        ..drawRect(
          bar.deflate(.75),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = focused ? onFocus : Color.lerp(rest, heard, share)!,
        )
        // Full from its start, as far as it was heard.
        ..drawRect(
          Rect.fromLTWH(bar.left, bar.top, bar.width * share, bar.height),
          Paint()..color = focused ? onFocus : heard,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
