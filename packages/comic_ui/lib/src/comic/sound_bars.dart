import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'ink.dart' show ComicFocusForm;
import 'parts/style_guard.dart';
import 'theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([ComicSoundBars.recording]). The bars are the teeth of one jagged
/// sound effect in ink, filled as far as it is heard; while it records, the
/// newest tooth stands in the colour of drama. It plays and records nothing
/// itself: give it the [levels] and where the player stands, and put the play
/// button and the time beside it. A press, a drag, the arrow keys (a second)
/// and the page keys (five) move through it when [onSeek] is given; a screen
/// reader hears the time and the length.
///
/// ```dart
/// ComicSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class ComicSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const ComicSoundBars({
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
  const ComicSoundBars.recording(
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

  /// This part's style, over [ComicComponentThemes.soundBarsStyle]: `fill` what
  /// is heard, `edge` the line, `iconColor` the newest tooth of a recording.
  ///
  /// Reads only `fill`, `edge`, `side` and `iconColor`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style, t.components.soundBarsStyle], const {});
    final level = this.level;
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          painter: _SoundInk(
            details,
            heard: look.backgroundColor ?? c.primary,
            ahead: c.card,
            newest: level == null ? null : look.iconColor ?? c.drama,
            line: look.side?.color ?? look.sideColor ?? c.darkModeLine,
            weight: look.side?.width ?? t.borderWidth(1.75),
            focus: t.focus,
            ringed: t.focusForm == ComicFocusForm.ring,
            shift: t.print.step(t.focus.width, Directionality.of(context)),
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          size: Size.infinite,
        );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: _tooth,
            height: _height,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: _tooth,
            height: _height,
            builder: paint,
          );
  }

  static const double _tooth = 9;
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _SoundInk extends CustomPainter {
  const _SoundInk(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.newest,
    required this.line,
    required this.weight,
    required this.focus,
    required this.ringed,
    required this.shift,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final Color heard;
  final Color ahead;

  /// The newest tooth of a recording; null: it is played.
  final Color? newest;
  final Color line;
  final double weight;
  final ComicFocusRing focus;
  final bool ringed;
  final Offset shift;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    final whole = Offset.zero & size;
    final each = size.width / count;
    final middle = size.height / 2;
    double x(double along) => rtl ? size.width - along : along;
    final over = <Offset>[], under = <Offset>[];
    for (final (i, level) in details.bars.indexed) {
      final start = (i - details.shift) * each;
      final tall = weight + (middle - 2 * weight) * level;
      over
        ..add(Offset(x(start), middle - weight))
        ..add(Offset(x(start + each * .35), middle - tall));
      under
        ..add(Offset(x(start), middle + weight))
        ..add(Offset(x(start + each * .65), middle + tall));
    }
    final end = (count - details.shift) * each;
    final effect = Path()
      ..addPolygon([...over, Offset(x(end), middle), ...under.reversed], true);
    final focused = details.states.contains(WidgetState.focused);
    final newest = this.newest;
    canvas
      ..save()
      // A recording moves on in it, tooth by tooth.
      ..clipRect(whole.inflate(newest == null ? focus.width : weight / 2));
    if (focused && !ringed) {
      final print = Paint()..color = focus.color;
      canvas
        ..drawPath(effect.shift(shift), print)
        ..drawPath(
          effect.shift(shift),
          print
            ..style = PaintingStyle.stroke
            ..strokeWidth = weight
            ..strokeJoin = StrokeJoin.round,
        );
    }
    Rect part(double from, double to) =>
        Rect.fromLTRB(x(from), 0, x(to), size.height);
    void fill(Rect area, Color color) => canvas
      ..save()
      ..clipRect(Rect.fromPoints(area.topLeft, area.bottomRight))
      ..drawPath(effect, Paint()..color = color)
      ..restore();
    if (newest == null) {
      final at = size.width * details.played;
      fill(part(0, at), heard);
      fill(part(at, size.width), ahead);
    } else {
      final last = size.width - each * (1 + details.shift);
      fill(part(0, last), heard);
      fill(part(last, size.width), newest);
    }
    canvas
      ..drawPath(
        effect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = weight
          ..strokeJoin = StrokeJoin.round
          ..color = line,
      )
      ..restore();
    if (focused && ringed) {
      canvas.drawRect(
        whole.inflate(focus.gap + focus.width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = focus.width
          ..color = focus.color,
      );
    }
  }

  @override
  bool shouldRepaint(_SoundInk old) => true;
}
