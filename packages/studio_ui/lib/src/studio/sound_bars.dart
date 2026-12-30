import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'surface.dart';
import 'theme.dart';

/// The sound of a voice message as bars, to play it and move through it, or one
/// that is being recorded ([StudioSoundBars.recording]).
///
/// It doesn't play or record: give it the [levels] and the [position], and put
/// the button to play and the time beside it. With [onSeek] a press, a drag,
/// the arrow keys (one second) and the page keys (five) move through it.
///
/// ```dart
/// StudioSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class StudioSoundBars extends StatelessWidget {
  /// A sound with [levels], played up to [position].
  const StudioSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is being recorded, at [level] now, from 0 to 1. Ten times a
  /// second a new bar comes in at the end, in the danger colour.
  const StudioSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud it is over its length, from 0 to 1, in as many steps as you have.
  final List<double> levels;

  /// How far it has been played.
  final Duration position;

  /// The whole length.
  final Duration duration;

  /// Called with the position to play from; null doesn't let the user move
  /// through it.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, from 0 to 1, while recording.
  final double? level;

  /// The name for a screen reader; null says "Voice message" or "Recording" in
  /// the user's language.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.soundBars].
  ///
  /// Uses only `backgroundColor` for the glass, `foregroundColor` for what was
  /// played, `sideColor` for the rest, `iconColor` for the newest bar of a
  /// recording, `shape`, `borderRadius`, `corners`, `depth` and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.soundBars], const {});
    final glass = layered.on(
      c.displayDecoration.copyWith(radius: theme.radiusSmall),
    );
    final dark = c.brightness == Brightness.dark;
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        StudioSurface(
          decoration: glass.copyWith(
            focus: c.focusRing.withValues(
              alpha: details.states.contains(WidgetState.focused) ? 1 : 0,
            ),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _SignalPainter(
              details,
              heard:
                  layered.foregroundColor ?? (dark ? c.indicator : c.litLegend),
              ahead: layered.sideColor ?? c.disabled,
              newest: level == null ? null : layered.iconColor ?? c.danger,
              glows: dark,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: _pitch,
            height: _height,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: _pitch,
            height: _height,
            builder: paint,
          );
  }

  static const double _pitch = 5;
  static const double _height = 44;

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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

class _SignalPainter extends CustomPainter {
  const _SignalPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.glows,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color ahead;

  /// The colour of the newest bar while recording; null when it is played.
  final Color? newest;
  final bool glows;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    // The bars keep clear of the well's ends.
    const end = StudioSpacing.small;
    final long = math.max(0.0, size.width - 2 * end);
    final each = long / count;
    final middle = size.height / 2;
    final tall = middle - StudioSpacing.small;
    double x(double along) => rtl ? size.width - end - along : end + along;
    final lit = Path(), dark = Path(), last = Path();
    for (final (i, level) in details.bars.indexed) {
      final along = (i - details.shift + .5) * each;
      final path = newest != null
          ? (i == count - 1 ? last : lit)
          : (i + .5) / count <= details.played
          ? lit
          : dark;
      path.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x(along), middle),
            width: each * .55,
            height: math.max(each * .55, 2 * tall * level),
          ),
          Radius.circular(each),
        ),
      );
    }
    void light(Path path, Color color) {
      if (glows) {
        canvas.drawPath(
          path,
          Paint()
            ..color = color.withValues(alpha: color.a * .45)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
      }
      canvas.drawPath(path, Paint()..color = color);
    }

    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(end / 2, 0, size.width - end / 2, size.height))
      ..drawPath(dark, Paint()..color = ahead);
    light(lit, heard);
    if (newest case final newest?) {
      light(last, newest);
    } else {
      final at = x(long * details.played);
      light(
        Path()..addRect(
          Rect.fromCenter(
            center: Offset(at, middle),
            width: 1.5,
            height: size.height - StudioSpacing.small,
          ),
        ),
        heard,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SignalPainter old) => true;
}
