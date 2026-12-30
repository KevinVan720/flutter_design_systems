import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'shared/window.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([ApplianceSoundBars.recording]). A level meter behind glass: each
/// bar is a column of small lamps, lit as far as the needle; while it records,
/// the newest column is red. It plays and records nothing itself: give it the
/// [levels] and where the player stands, and put the play button and the time
/// beside it. A press, a drag, the arrow keys (a second) and the page keys
/// (five) move through it when [onSeek] is given; a screen reader hears the
/// time and the length.
///
/// ```dart
/// ApplianceSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class ApplianceSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const ApplianceSoundBars({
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
  const ApplianceSoundBars.recording(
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

  /// This part's style, over [ApplianceThemeData.soundBarsStyle]: `fill` and
  /// the corners the glass, `foreground` the lamps that were heard and the
  /// needle, `edge` the ones still to come, `iconColor` the newest column of a
  /// recording.
  ///
  /// Doesn't use `side`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`. Also uses `iconColor`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final glass = layered.on(
      applianceWindowDecoration(
        theme,
        ApplianceSurfaceDecoration.well(
          c,
          fill: c.display,
          radius: theme.radiusWell,
        ),
      ),
      colors: c,
    );
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        ApplianceSurface(
          decoration: glass.copyWith(
            focus: details.states.contains(WidgetState.focused)
                ? c.focus
                : c.focus.withValues(alpha: 0),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _LevelsPainter(
              details,
              unlit: applianceDisplaySlot(c),
              heard: layered.foregroundColor ?? c.displaySignal,
              ahead: layered.sideColor ?? applianceDisplayFaint(c, .55),
              newest: level == null ? null : layered.iconColor ?? c.danger,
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

  static const double _pitch = 6;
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

class _LevelsPainter extends CustomPainter {
  const _LevelsPainter(
    this.details, {
    required this.unlit,
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color unlit;
  final Color heard;
  final Color ahead;

  /// The newest column of a recording; null: it is played.
  final Color? newest;
  final bool rtl;

  /// The lamps of a column.
  static const _lamps = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    // The bars keep clear of the well's ends.
    const end = ApplianceSpacing.small;
    final long = math.max(0.0, size.width - 2 * end);
    final each = long / count;
    final tall = size.height - 2 * ApplianceSpacing.small;
    final step = tall / _lamps;
    double x(double along) => rtl ? size.width - end - along : end + along;
    final off = Path(), lit = Path(), pale = Path(), last = Path();
    for (final (i, level) in details.bars.indexed) {
      final along = (i - details.shift + .5) * each;
      final on = newest != null
          ? (i == count - 1 ? last : lit)
          : (i + .5) / count <= details.played
          ? lit
          : pale;
      final high = math.max(1, (level * _lamps).round());
      for (var lamp = 0; lamp < _lamps; lamp++) {
        (lamp < high ? on : off).addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(
                x(along),
                size.height - ApplianceSpacing.small - (lamp + .5) * step,
              ),
              width: each * .66,
              height: step * .62,
            ),
            const Radius.circular(.75),
          ),
        );
      }
    }
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(end / 2, 0, size.width - end / 2, size.height))
      ..drawPath(off, Paint()..color = unlit)
      ..drawPath(pale, Paint()..color = ahead)
      ..drawPath(lit, Paint()..color = heard);
    if (newest case final newest?) {
      canvas.drawPath(last, Paint()..color = newest);
    } else {
      final at = x(long * details.played);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(at, size.height / 2),
          width: 1.5,
          height: size.height - ApplianceSpacing.small,
        ),
        Paint()..color = heard,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LevelsPainter old) => true;
}
