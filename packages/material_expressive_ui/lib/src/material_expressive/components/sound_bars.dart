import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../parts/focus_ring.dart';
import '../parts/part_style.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../theme.dart';

/// Sound shown as bars, for a voice message to play or one being recorded.
///
/// It plays and records nothing itself. Give it the [levels] and the player's
/// position, and put a play button and the time beside it. With [onSeek], a
/// press, a drag, the arrow keys (one second) and the page keys (five) move the
/// position.
///
/// ```dart
/// const ExpressiveSoundBars(levels: [.2, .7, .4], position: Duration(seconds: 4), duration: Duration(seconds: 21))
/// ```
class ExpressiveSoundBars extends StatelessWidget {
  /// The bars of a sound with [levels].
  const ExpressiveSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// The bars of a sound that is being recorded, with the current [level].
  const ExpressiveSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// How loud the sound is, from its start to its end, each from 0 to 1. Any
  /// number of values fits.
  final List<double> levels;

  /// The current position of the player.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the new position; null means it can't be changed.
  final ValueChanged<Duration>? onSeek;

  /// How loud the sound is now, from 0 to 1.
  final double? level;

  /// The name for a screen reader; "Voice message" or "Recording" in the app's
  /// language when null.
  final String? semanticLabel;

  /// Its style, over [ExpressiveThemeData.soundBarsTheme].
  ///
  /// Uses only `backgroundColor` for what was played and `outline` for the
  /// rest.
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
