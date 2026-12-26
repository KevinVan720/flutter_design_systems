import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'surface.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([GlossSoundBars.recording]). Rods of gel stand in a well, jade as
/// far as the pearl bead that is moved along them and clouded beyond it; while
/// it records, the newest is ruby. It plays and records nothing itself: give it
/// the [levels] and where the player stands, and put the play button and the
/// time beside it. A press, a drag, the arrow keys (a second) and the page keys
/// (five) move through it when [onSeek] is given; a screen reader hears the
/// time and the length.
///
/// ```dart
/// GlossSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class GlossSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const GlossSoundBars({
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
  const GlossSoundBars.recording(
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

  /// This part's style, over [GlossThemeData.soundBarsStyle]: `fill` and the
  /// corners the well, `foreground` the rods that were heard, `edge` the ones
  /// still to come, `iconColor` the newest of a recording.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth`, `shadows` and `iconColor`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final direction = Directionality.of(context);
    final well = glossStyledDecoration(
      GlossSurfaceDecoration.well(
        c,
        radius: theme.shapeScheme.corners.radius(RawCorner.medium),
      ),
      theme,
      layered,
      direction,
      step: RawCorner.medium,
    );
    final level = this.level;
    final heard = layered.foregroundColor;
    final newest = layered.iconColor;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        GlossSurface(
          decoration: well.copyWith(
            focus: glossFocusOf(
              c,
              focused: details.states.contains(WidgetState.focused),
            ),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _RodsPainter(
              details,
              heard: heard == null
                  ? [c.jadeTop, c.jade, c.jadeBottom]
                  : [heard, heard, heard],
              ahead: layered.sideColor ?? c.textDisabled.withValues(alpha: .6),
              newest: level == null
                  ? null
                  : newest == null
                  ? [c.dangerTop, c.dangerFill, c.dangerBottom]
                  : [newest, newest, newest],
              shine: c.onJade,
              theme: theme,
              movable: onSeek != null,
              textDirection: direction,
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

class _RodsPainter extends CustomPainter {
  const _RodsPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.shine,
    required this.theme,
    required this.movable,
    required this.textDirection,
  });

  final RawSoundBarsDetails details;
  final List<Color> heard;
  final Color ahead;

  /// The newest rod of a recording; null: it is played.
  final List<Color>? newest;
  final Color shine;
  final GlossThemeData theme;

  /// Whether there is a bead to move along the rods.
  final bool movable;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    // The bars keep clear of the well's ends.
    const end = GlossSpacing.small;
    final long = math.max(0.0, size.width - 2 * end);
    final each = long / count;
    final wide = each * .6;
    final middle = size.height / 2;
    final tall = middle - GlossSpacing.small;
    double x(double along) => textDirection == TextDirection.rtl
        ? size.width - end - along
        : end + along;
    final lit = Path(), dull = Path(), last = Path(), light = Path();
    for (final (i, level) in details.bars.indexed) {
      final along = (i - details.shift + .5) * each;
      final rod = Rect.fromCenter(
        center: Offset(x(along), middle),
        width: wide,
        height: math.max(wide, 2 * tall * level),
      );
      final isLast = newest != null && i == count - 1;
      final isLit = newest != null || (i + .5) / count <= details.played;
      (isLast
              ? last
              : isLit
              ? lit
              : dull)
          .addRRect(RRect.fromRectAndRadius(rod, Radius.circular(wide / 2)));
      if (isLit && rod.height > wide * 2) {
        light.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              rod.left + wide * .28,
              rod.top + wide * .35,
              wide * .44,
              rod.height * .4,
            ),
            Radius.circular(wide * .22),
          ),
        );
      }
    }
    Paint gel(List<Color> colors) => Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, middle - tall),
        Offset(0, middle + tall),
        colors,
        const [0, .5, 1],
      );
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(end / 2, 0, size.width - end / 2, size.height))
      ..drawPath(dull, Paint()..color = ahead)
      ..drawPath(lit, gel(heard));
    if (newest case final newest?) canvas.drawPath(last, gel(newest));
    // The light that runs down the crown of each.
    canvas
      ..drawPath(light, Paint()..color = shine.withValues(alpha: .34))
      ..restore();
    if (newest != null || !movable) return;
    const bead = 16.0;
    final at = x(long * details.played);
    paintGlossSurface(
      canvas,
      Rect.fromCenter(
        center: Offset(
          at.clamp(bead * .7, math.max(bead * .7, size.width - bead * .7)),
          middle,
        ),
        width: bead,
        height: bead,
      ),
      GlossSurfaceDecoration.pearl(theme.colors),
      brightness: theme.colors.brightness,
      glaze: theme.glaze,
    );
  }

  @override
  bool shouldRepaint(_RodsPainter old) => true;
}
