import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// Sound as bars, for a voice message or, with [FrostedSoundBars.recording],
/// while one is recorded. What was played already is darker.
///
/// It plays and records nothing itself: give it the [levels] and the [position]
/// of your player. With [onSeek] a press, a drag and the keys change the
/// position: the arrow keys by a second, Page Up and Page Down by five.
///
/// ```dart
/// FrostedSoundBars(levels: const [.2, .7, .4], position: const
/// Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
class FrostedSoundBars extends StatelessWidget {
  /// The sound of [levels], played up to [position].
  const FrostedSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is recorded, with the current [level] from 0 to 1. New bars
  /// come at the end.
  const FrostedSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is along its length, each from 0 to 1.
  final List<double> levels;

  /// How much is played.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the new position; null for a sound without one.
  final ValueChanged<Duration>? onSeek;

  /// How loud the recording is now.
  final double? level;

  /// Its name for a screen reader; null says a voice message or a recording, in
  /// the reader's language.
  final String? semanticLabel;

  /// Its style, over [FrostedComponentThemes.soundBars].
  ///
  /// Uses only `backgroundColor`, for the bars already played, and
  /// `foregroundColor`, for the others.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final own = RawStyleOf([
      style,
      context.frostedTheme.components.soundBars,
    ], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            waiting:
                own.foregroundColor ??
                t.colorScheme.textPrimary.withValues(alpha: .4),
            heard: own.backgroundColor ?? t.colorScheme.accent,
            focus: t.colorScheme.accent,
            corner: t.corner(RawCorner.small, FrostedCorners.r10),
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 5,
            height: 32,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 5,
            height: 32,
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
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.waiting,
    required this.heard,
    required this.focus,
    required this.corner,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color waiting;
  final Color heard;
  final Color focus;
  final double corner;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final count = details.bars.length;
    final each = size.width / count;
    final bars = Path();
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      final height = math.max(3.0, size.height * level);
      bars.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rtl ? size.width - at : at, size.height / 2),
            width: 3,
            height: height,
          ),
          const Radius.circular(1.5),
        ),
      );
    }
    canvas
      ..save()
      ..clipRect(whole)
      ..drawPath(bars, Paint()..color = waiting);
    // Ink over them as far as they are heard.
    final played = size.width * details.played;
    canvas
      ..clipRect(
        rtl
            ? Rect.fromLTRB(size.width - played, 0, size.width, size.height)
            : Rect.fromLTWH(0, 0, played, size.height),
      )
      ..drawPath(bars, Paint()..color = heard)
      ..restore();
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(whole.inflate(4), Radius.circular(corner)),
        Paint()
          ..color = focus
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
