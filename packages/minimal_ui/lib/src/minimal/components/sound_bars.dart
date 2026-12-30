import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../theme.dart';

/// A voice message as bars, as far as it was heard.
/// [MinimalSoundBars.recording] shows one that is being recorded.
///
/// It doesn't play or record anything: your app does that, and puts a play
/// button and the time beside it.
///
/// ```dart
/// MinimalSoundBars(levels: const [.2, .7, .4], position: const Duration(seconds: 4), duration: const Duration(seconds: 21))
/// ```
class MinimalSoundBars extends StatelessWidget {
  /// The bars of [levels], heard as far as [position].
  const MinimalSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// The bars of a recording. Give it the new [level] again and again, from 0
  /// to 1.
  const MinimalSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud it is from start to end, each from 0 to 1.
  final List<double> levels;

  /// How far it was heard.
  final Duration position;

  /// The whole length.
  final Duration duration;

  /// Called with the place to play from; null for bars that can't be moved
  /// through.
  final ValueChanged<Duration>? onSeek;

  /// How loud a recording is now, from 0 to 1.
  final double? level;

  /// The name for a screen reader; null says that it is a voice message or a
  /// recording.
  final String? semanticLabel;

  /// Its style, over [MinimalComponentThemes.soundBars]. `backgroundColor` is
  /// what was heard, `sideColor` the rest.
  ///
  /// Uses only `backgroundColor` and `sideColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final own = RawStyleOf([
      style,
      context.minimalTheme.components.soundBars,
    ], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            heard: own.backgroundColor ?? t.primary,
            rest: own.sideColor ?? t.borderStrong,
            ring: t.ring,
            ringWidth: t.focusWidth,
            ringShape: t.shapes.mark,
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
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(ObjectFlagProperty<ValueChanged<Duration>?>.has('onSeek', onSeek))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.ring,
    required this.ringWidth,
    required this.ringShape,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color rest;
  final Color ring;
  final double ringWidth;
  final OutlinedBorder ringShape;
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
          width: 2,
          height: math.max(2, size.height * level),
        ),
        const Radius.circular(1),
      );
      final share = (details.played * count - i).clamp(0.0, 1.0);
      canvas.drawRRect(bar, Paint()..color = Color.lerp(rest, heard, share)!);
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawPath(
        ringShape.getOuterPath(whole.inflate(2 + ringWidth / 2)),
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
