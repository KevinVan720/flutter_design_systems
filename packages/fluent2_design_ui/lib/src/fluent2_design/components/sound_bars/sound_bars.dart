import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([Fluent2SoundBars.recording]). Round bars in
/// the slider's rail grey, in the brand as far as they were heard.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// Fluent2SoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
class Fluent2SoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const Fluent2SoundBars({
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
  const Fluent2SoundBars.recording(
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

  /// This part's style, over [Fluent2ComponentThemes.soundBars]: `fill` what was
  /// heard, `edge` the rest.
  ///
  /// Reads only `fill` and `edge`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final own = RawStyleOf([
      style,
      context.fluent2Theme.components.soundBars,
    ], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            heard: own.backgroundColor ?? t.colors.compoundBrandBackground,
            rest: own.sideColor ?? t.colors.neutralStrokeAccessible,
            focusOuter: t.colors.strokeFocus2,
            focusInner: t.colors.strokeFocus1,
            radius: t.radiusMedium,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 6,
            height: 32,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 6,
            height: 32,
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.focusOuter,
    required this.focusInner,
    required this.radius,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color rest;
  final Color focusOuter;
  final Color focusInner;
  final double radius;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    final count = details.bars.length;
    final each = size.width / count;
    canvas
      ..save()
      ..clipRect(whole);
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      final bar = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(rtl ? size.width - at : at, size.height / 2),
          width: 3,
          height: math.max(3, size.height * level),
        ),
        const Radius.circular(1.5),
      );
      final share = (details.played * count - i).clamp(0.0, 1.0);
      canvas.drawRRect(bar, Paint()..color = Color.lerp(rest, heard, share)!);
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      final ring = Paint()..style = PaintingStyle.stroke;
      RRect round(double by) =>
          RRect.fromRectAndRadius(whole.inflate(by), Radius.circular(radius));
      canvas
        ..drawRRect(
          round(1.5),
          ring
            ..color = focusInner
            ..strokeWidth = 1,
        )
        ..drawRRect(
          round(3),
          ring
            ..color = focusOuter
            ..strokeWidth = 2,
        );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
