import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/effects.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Sound shown as bars, for a voice message to play or one being recorded. The
/// part that was played is lit.
///
/// It plays and records nothing itself. Give it the [levels] and the player's
/// position, and put a play button and the time beside it. With [onSeek], a
/// press, a drag, the arrow keys (one second) and the page keys (five) move
/// through the sound. A screen reader says the position and the length.
///
/// ```dart
/// StreamlineSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class StreamlineSoundBars extends StatelessWidget {
  /// Bars for [levels], played up to [position].
  const StreamlineSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// Bars of a sound being recorded, whose loudness now is [level], from 0 to
  /// 1. Ten times a second a new bar comes in at the end.
  const StreamlineSoundBars.recording(
    double this.level, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : levels = const [],
       position = Duration.zero,
       duration = Duration.zero,
       onSeek = null;

  /// The loudness along the sound, from 0 to 1, in any number.
  final List<double> levels;

  /// The position of the player.
  final Duration position;

  /// The length of the sound.
  final Duration duration;

  /// Called with the position to play from; null shows the bars without input.
  final ValueChanged<Duration>? onSeek;

  /// The loudness now, while it is being recorded.
  final double? level;

  /// The name for a screen reader; null says that it is a voice message or a
  /// recording, in the user's language.
  final String? semanticLabel;

  /// Its style, over [StreamlineThemeData.soundBarsStyle]. Uses
  /// `backgroundColor` for the bars that were played, `sideColor` for the
  /// others, and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).soundBarsStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final m = Metal.of(context);
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        StreamlinePaint(
          size: Size.infinite,
          painter: _GrillePainter(
            details,
            m,
            heard: layered.backgroundColor,
            ahead: layered.sideColor ?? Color.lerp(c.slot, c.cream, .5)!,
            direction: Directionality.of(context),
          ),
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 7,
            height: 44,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 7,
            height: 44,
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _GrillePainter extends CustomPainter {
  const _GrillePainter(
    this.details,
    this.m, {
    required this.heard,
    required this.ahead,
    required this.direction,
  });

  final RawSoundBarsDetails details;
  final Metal m;
  final Color? heard;
  final Color ahead;
  final TextDirection direction;

  @override
  void paint(Canvas c, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    final whole = rr(
      Offset.zero & size,
      math.min(m.theme.shapes.field, size.height / 2),
    );
    final focused = details.states.contains(WidgetState.focused);
    if (focused) m.footLamp(c, whole, 1);
    final face = m.bezel(c, whole, 2.4, shadow: .5);
    c.rrect(face, Ink(m.colors.slot));
    innerShadowAll(c, face, 1.6, const Color(0x88000000), dy: .8);
    if (focused) m.rimLamp(c, whole, face, 1, from: .1);
    final each = (face.width - 12) / count;
    final room = face.height - 9;
    final lamp = heard;
    c
      ..save()
      ..clipRRect(face);
    for (final (i, level) in details.bars.indexed) {
      final along = 6 + (i + .5 - details.shift) * each;
      final x = direction == TextDirection.rtl
          ? face.right - along
          : face.left + along;
      final tall = math.max(3.0, room * level);
      Rect bar(double tall) => Rect.fromCenter(
        center: Offset(x, face.center.dy),
        width: 3.2,
        height: tall,
      );
      final over = (details.played * count - i).clamp(0.0, 1.0);
      if (over < 1) {
        c.rrect(rr(bar(tall), 1.6), Ink(withA(ahead, ahead.a * (1 - over))));
      }
      if (over > 0) {
        c.rrect(
          rr(bar(tall), 1.6),
          vgrad(bar(room), [
            for (final light
                in lamp == null
                    ? const [
                        Color(0xFFFFB347),
                        Color(0xFFFFE2A8),
                        Color(0xFFFFB347),
                      ]
                    : [lamp, lighten(lamp, .4), lamp])
              withA(light, over),
          ]),
        );
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_GrillePainter old) => true;
}
