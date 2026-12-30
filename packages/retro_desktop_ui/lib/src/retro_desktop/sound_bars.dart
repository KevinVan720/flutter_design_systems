import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'pixels.dart';
import 'press.dart';
import 'theme.dart';

/// A voice message as bars, to play or to record.
///
/// It plays nothing itself: give it the [levels] and the [position] of your
/// player, and put a play button beside it. With [onSeek], one can move through
/// it with the mouse, a finger or the arrow keys.
///
/// ```dart
/// RetroDesktopSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class RetroDesktopSoundBars extends StatelessWidget {
  /// A message with [levels], played up to [position].
  const RetroDesktopSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A message that is being recorded, with a new bar for [level] ten times a
  /// second.
  const RetroDesktopSoundBars.recording(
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

  /// How much of it was played.
  final Duration position;

  /// How long it is.
  final Duration duration;

  /// Called with where to play from; null doesn't let one move through it.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, from 0 to 1, while recording.
  final double? level;

  /// The name for a screen reader; null takes one in the app's language.
  final String? semanticLabel;

  /// Its style, over [RetroDesktopThemeData.soundBarsTheme].
  ///
  /// `backgroundColor` is the panel, `foregroundColor` the bars that were
  /// played, `sideColor` the others and `iconColor` the newest one of a
  /// recording. It uses only these.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, t.soundBarsTheme], get, const {});
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        RetroDesktopHighlight(
          shape: t.shapes.small,
          focused: details.states.contains(WidgetState.focused),
          child: RetroDesktopPixelPaint(
            painter: _BlocksPainter(
              details,
              colors: c,
              well: slot((s) => s.backgroundColor) ?? c.paper,
              heard: slot((s) => s.foregroundColor) ?? c.highlight,
              ahead:
                  slot((s) => s.sideColor) ??
                  (c.brightness == Brightness.dark ? c.control : c.bevelDark),
              newest: level == null
                  ? null
                  : slot((s) => s.iconColor) ?? c.illustration.stop,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
            child: const SizedBox.expand(),
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: _column,
            height: _height,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: _column,
            height: _height,
            builder: paint,
          );
  }

  static const double _column = 6;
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _BlocksPainter extends RetroDesktopPixelPainter {
  const _BlocksPainter(
    this.details, {
    required this.colors,
    required this.well,
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final RetroDesktopColors colors;
  final Color well;
  final Color heard;
  final Color ahead;

  /// The colour of the newest bar of a recording; null while playing.
  final Color? newest;
  final bool rtl;

  @override
  void paint(RetroDesktopPixelGrid px, Size size) {
    retroDesktopInset(
      px,
      size,
      fill: well,
      outerShade: colors.bevelDark,
      outerLight: colors.bevelLight,
      innerDark: colors.bevelDarker,
      innerBody: colors.platinum,
    );
    final count = details.bars.length;
    if (count == 0) return;
    // Blocks three high with one between, from the foot of the well, which
    // keeps an edge clear round them.
    const block = 3.0, pitch = 4.0, edge = 3.0;
    final each = (size.width - 2 * edge) / count;
    final rows = ((size.height - 2 * edge) / pitch).floor();
    for (final (i, level) in details.bars.indexed) {
      final from = edge + i * each + 1;
      final to = from + each - 2;
      if (to <= from) continue;
      final Color color;
      if (newest case final newest?) {
        color = i == count - 1 ? newest : heard;
      } else {
        color = (i + .5) / count <= details.played ? heard : ahead;
      }
      final lit = math.max(1, (level * rows).round());
      for (var row = 0; row < lit; row++) {
        final foot = size.height - edge - row * pitch;
        px.fill(
          rtl
              ? Rect.fromLTRB(
                  size.width - to,
                  foot - block,
                  size.width - from,
                  foot,
                )
              : Rect.fromLTRB(from, foot - block, to, foot),
          color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BlocksPainter old) => true;
}
