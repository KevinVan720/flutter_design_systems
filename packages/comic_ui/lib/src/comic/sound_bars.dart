import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'ink.dart' show ComicFocusForm;
import 'parts/style_guard.dart';
import 'theme.dart';

/// Sound shown as bars, for a voice message to play or one being recorded. The
/// part that was played is filled.
///
/// It plays and records nothing itself. Give it the [levels] and the player's
/// position, and put a play button and the time beside it.
///
/// With [onSeek], a press, a drag, the arrow keys (one second) and the page
/// keys (five) move the position.
///
/// ```dart
/// ComicSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class ComicSoundBars extends StatelessWidget {
  /// The bars of a sound with [levels].
  const ComicSoundBars({
    super.key,
    required this.levels,
    required this.position,
    required this.duration,
    this.onSeek,
    this.semanticLabel,
    this.style,
  }) : level = null;

  /// The bars of a sound that is being recorded, with the current [level].
  const ComicSoundBars.recording(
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

  /// Its style, over [ComicComponentThemes.soundBarsStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side` and `iconColor`.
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

  /// The newest bar of a recording; null when playing.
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
