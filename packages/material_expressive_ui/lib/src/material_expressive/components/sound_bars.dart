import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../parts/focus_ring.dart';
import '../parts/part_style.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([ExpressiveSoundBars.recording]). Drawn as Material's
/// slider is: thick round bars in the primary colour as far as they were
/// heard, an upright handle there, the rest in the secondary container.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// const ExpressiveSoundBars(levels: [.2, .7, .4], position: Duration(seconds: 4), duration: Duration(seconds: 21))
/// ```
class ExpressiveSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const ExpressiveSoundBars({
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
  const ExpressiveSoundBars.recording(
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

  /// This part's style, over [ExpressiveThemeData.soundBarsTheme]: `backgroundColor` what was
  /// heard, `outline` the rest.
  ///
  /// Reads only `backgroundColor` and `outline`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final c = context.expressiveTheme.colors;
    final own = ExpressivePartStyle(
      context.expressiveTheme.soundBarsTheme,
      style,
    );
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            heard: own.background ?? c.primary,
            rest: own.outline ?? c.secondaryContainer,
            focus: c.secondary,
            focusShape: context.expressiveTheme.shapes.small,
            handle: onSeek != null,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 8,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 8,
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// A bar, and the room the handle keeps from the bars on either side.
const double _barWidth = 5;
const double _handleRoom = 4;

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.rest,
    required this.focus,
    required this.focusShape,
    required this.handle,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color rest;
  final Color focus;
  final OutlinedBorder focusShape;
  final bool handle;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    final each = size.width / count;
    final played = details.played.clamp(0.0, 1.0) * size.width;
    // Pressed, the handle is half as wide, as the slider's is.
    final thick = details.states.contains(WidgetState.pressed) ? 2.0 : 4.0;
    final centre = played.clamp(2.0, math.max(2.0, size.width - 2)).toDouble();
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final fill = Paint();
    for (final (i, level) in details.bars.indexed) {
      final at = (i + .5 - details.shift) * each;
      // The bars leave the handle room, as the slider's track does.
      if (handle && (at - centre).abs() < _barWidth / 2 + _handleRoom) continue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(at, size.height / 2),
            width: _barWidth,
            height: math.max(_barWidth, size.height * level),
          ),
          const Radius.circular(_barWidth / 2),
        ),
        fill
          ..color = Color.lerp(
            rest,
            heard,
            (details.played * count - i).clamp(0.0, 1.0),
          )!,
      );
    }
    if (handle) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centre, size.height / 2),
            width: thick,
            height: size.height,
          ),
          const Radius.circular(2),
        ),
        fill..color = heard,
      );
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      expressivePaintFocusRing(
        canvas,
        Offset.zero & size,
        focusShape,
        color: focus,
        thickness: ExpressiveFocusRing.thickness,
        offset: ExpressiveFocusRing.offset,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
