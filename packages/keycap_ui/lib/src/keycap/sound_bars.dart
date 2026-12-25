import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([KeycapSoundBars.recording]). Narrow keys stand in a well, each as
/// tall as the sound, in the accent's plastic as far as it has played; while it
/// records, the newest is a danger key. It plays and records nothing itself:
/// give it the [levels] and where the player stands, and put the play button
/// and the time beside it. A press, a drag, the arrow keys (a second) and the
/// page keys (five) move through it when [onSeek] is given; a screen reader
/// hears the time and the length.
///
/// ```dart
/// KeycapSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class KeycapSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const KeycapSoundBars({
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
  const KeycapSoundBars.recording(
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

  /// This part's style, over [KeycapThemeData.soundBarsStyle]: `fill` and the
  /// corners the well, `foreground` the keys that were heard, `edge` the ones
  /// still to come, `iconColor` the newest of a recording.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `shape`, `borderRadius`,
  /// `corners` and `iconColor`.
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

  /// A key's face and its front.
  final (Color, Color) heard;
  final (Color, Color) ahead;

  /// The newest key of a recording; null: it is played.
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
