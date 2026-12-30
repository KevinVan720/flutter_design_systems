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

/// Sound as bars: a voice message to play and move through, or one being
/// recorded. The slots of a loudspeaker's grille, lit from behind as far as it
/// was heard. It plays and records nothing itself: give it the [levels] and
/// where the player stands, and put the play button and the time beside it. A
/// press, a drag, the arrow keys (a second) and the page keys (five) move
/// through it when [onSeek] is given; a screen reader hears the time and the
/// length.
///
/// ```dart
/// StreamlineSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class StreamlineSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const StreamlineSoundBars({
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
  const StreamlineSoundBars.recording(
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

  /// This part's style, over [StreamlineThemeData.soundBarsStyle]: `fill` the
  /// slots that were heard, `edge` the others.
  ///
  /// Reads only `fill`, `edge` and [StreamlineFinishStyle.asStyle].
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
