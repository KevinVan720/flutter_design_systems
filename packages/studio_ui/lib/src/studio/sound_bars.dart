import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'surface.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([StudioSoundBars.recording]). The signal runs along a strip of
/// glass, lit as far as the playhead; while it records, the newest bar is red.
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// StudioSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class StudioSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const StudioSoundBars({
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
  const StudioSoundBars.recording(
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

  /// This part's style, over [StudioComponentThemes.soundBars]: `fill` and the
  /// corners the glass, `foreground` what is heard and the playhead, `edge`
  /// what is still to come, `iconColor` the newest bar of a recording.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `shape`, `borderRadius`,
  /// `corners`, `depth`, `shadows` and `iconColor`.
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

  /// The newest bar of a recording; null: it is played.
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
