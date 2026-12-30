import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'theme.dart';

/// The sound of a voice message as bars, to play it and move through it, or one
/// that is being recorded ([KeycapSoundBars.recording]).
///
/// It doesn't play or record: give it the [levels] and the [position], and put
/// the play button and the time beside it. With [onSeek], a press, a drag and
/// the arrow keys move through it.
///
/// ```dart
/// KeycapSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class KeycapSoundBars extends StatelessWidget {
  /// A sound with [levels], played up to [position].
  const KeycapSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// A sound that is being recorded, at [level] now, from 0 to 1. Ten times a
  /// second a new bar comes in at the end.
  const KeycapSoundBars.recording(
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

  /// The current position.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the position to play from; null doesn't let the user move
  /// through it.
  final ValueChanged<Duration>? onSeek;

  /// How loud it is now, from 0 to 1, while recording.
  final double? level;

  /// The name for a screen reader; null says "Voice message" or "Recording" in
  /// the user's language.
  final String? semanticLabel;

  /// The style; it overrides [KeycapThemeData.soundBarsStyle].
  /// `backgroundColor` is for the area behind the bars, `foregroundColor` for
  /// what was played, `sideColor` for the rest, and `iconColor` for the newest
  /// bar of a recording. Uses only `backgroundColor`, `foregroundColor`,
  /// `sideColor`, `shape`, `borderRadius`, `corners` and `iconColor`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final level = this.level;
    // An app's colour as a key's plastic: its face, and its front in the shade.
    (Color, Color) plastic(Color? own, KeycapCapColors cap) => own == null
        ? (cap.top, cap.front)
        : (own, Color.lerp(own, c.shadow, .35)!);
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        KeycapWell(
          style: KeycapStyle.layered([style, theme.soundBarsStyle]),
          radius: BorderRadius.circular(theme.radius(RawCorner.small)),
          borderColor: details.states.contains(WidgetState.focused)
              ? keycapFocusLight(c)
              : null,
          child: CustomPaint(
            size: Size.infinite,
            painter: _KeysPainter(
              details,
              heard: plastic(layered.foregroundColor, c.accent),
              ahead: plastic(layered.sideColor, c.alpha),
              newest: level == null
                  ? null
                  : plastic(layered.iconColor, c.danger),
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

class _KeysPainter extends CustomPainter {
  const _KeysPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.rtl,
  });

  final RawSoundBarsDetails details;

  /// The two colours of the bars that were played: of the top and of the front.
  final (Color, Color) heard;
  final (Color, Color) ahead;

  /// The colours of the newest bar of a recording; null when nothing is being
  /// recorded.
  final (Color, Color)? newest;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    // The bars keep clear of the well's ends.
    const end = KeycapSpacing.small;
    final long = math.max(0.0, size.width - 2 * end);
    final each = long / count;
    const foot = 2.0;
    final floor = size.height - KeycapSpacing.small;
    final tall = floor - KeycapSpacing.small;
    double x(double along) => rtl ? size.width - end - along : end + along;
    // Each key: its front, then its face over it.
    final fronts = [Path(), Path(), Path()];
    final faces = [Path(), Path(), Path()];
    for (final (i, level) in details.bars.indexed) {
      final along = (i - details.shift + .5) * each;
      final kind = newest != null
          ? (i == count - 1 ? 2 : 0)
          : (i + .5) / count <= details.played
          ? 0
          : 1;
      final wide = each * .72;
      final high = math.max(wide + foot, tall * level);
      final key = Rect.fromLTWH(x(along) - wide / 2, floor - high, wide, high);
      final round = Radius.circular(wide * .32);
      fronts[kind].addRRect(RRect.fromRectAndRadius(key, round));
      faces[kind].addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(key.left, key.top, key.right, key.bottom - foot),
          round,
        ),
      );
    }
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(end / 2, 0, size.width - end / 2, size.height));
    for (final (kind, plastic) in [heard, ahead, newest ?? heard].indexed) {
      canvas
        ..drawPath(fronts[kind], Paint()..color = plastic.$2)
        ..drawPath(faces[kind], Paint()..color = plastic.$1);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KeysPainter old) => true;
}
