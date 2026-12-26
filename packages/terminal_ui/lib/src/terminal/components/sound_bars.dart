import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/control.dart';
import '../style.dart';
import '../theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded ([TermSoundBars.recording]). Block cells, `▁▂▃▄▅▆▇█`, lit a cell at
/// a
/// time as they are heard.
///
/// It plays and records nothing itself: give it the [levels] and where the
/// player stands, and put the play button and the time beside it. A press, a
/// drag, the arrow keys (a second) and the page keys (five) move through it
/// when [onSeek] is given; a screen reader hears the time and the length.
///
/// ```dart
/// TermSoundBars(levels: const [.2, .7, .4], position: const Duration(seconds:
/// 4), duration: const Duration(seconds: 21))
/// ```
class TermSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const TermSoundBars({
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
  const TermSoundBars.recording(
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

  /// This part's style, over the theme's
  /// [TermComponentThemes.soundBars]: `backgroundColor` the cells heard,
  /// `foregroundColor` those still to come.
  ///
  /// Reads only `backgroundColor` and `foregroundColor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([
      style,
      TermTheme.of(context).components.soundBars,
    ], const {});
    Widget paint(BuildContext context, RawSoundBarsDetails details) =>
        CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            details,
            grid: grid,
            heard: own.backgroundColor ?? theme.accent,
            waiting: own.foregroundColor ?? theme.dim,
            stroke: termStrokeWidth(theme, grid),
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        );
    final level = this.level;
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: grid.cellWidth,
            height: grid.lineHeight,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: grid.cellWidth,
            height: grid.lineHeight,
            builder: paint,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('levels', levels.length))
      ..add(ObjectFlagProperty<ValueChanged<Duration>?>.has('onSeek', onSeek))
      ..add(DiagnosticsProperty<Duration>('position', position))
      ..add(DiagnosticsProperty<Duration>('duration', duration))
      ..add(DoubleProperty('level', level, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.grid,
    required this.heard,
    required this.waiting,
    required this.stroke,
    required this.rtl,
  });

  final RawSoundBarsDetails details;
  final TermGrid grid;
  final Color heard;
  final Color waiting;
  final double stroke;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = grid.cellWidth;
    final lit = (details.played * details.bars.length).round();
    for (final (i, level) in details.bars.indexed) {
      final height = size.height * (level * 8).round().clamp(1, 8) / 8;
      final left = rtl ? size.width - (i + 1) * cell : i * cell;
      canvas.drawRect(
        // The gap a terminal leaves: a stroke.
        Rect.fromLTWH(left, size.height - height, cell - stroke, height),
        Paint()..color = i < lit ? heard : waiting,
      );
    }
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawRect(
        (Offset.zero & size).inflate(stroke * 2),
        Paint()
          ..color = heard
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
