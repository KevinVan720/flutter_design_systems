import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/strain.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Sound as bars: a voice message to play and move through, or one being
/// recorded. Bars of plastic: the ones heard are under load and show its
/// colours, more of them the louder they are, and the others are clear. It
/// plays and records nothing itself: give it the [levels] and where the player
/// stands, and put the play button and the time beside it. A press, a drag, the
/// arrow keys (a second) and the page keys (five) move through it when [onSeek]
/// is given; a screen reader hears the time and the length.
///
/// ```dart
/// PolariscopeSoundBars(
///   levels: const [.2, .7, .4],
///   position: const Duration(seconds: 4),
///   duration: const Duration(seconds: 21),
/// )
/// ```
class PolariscopeSoundBars extends StatelessWidget {
  /// Sound of [levels], heard as far as [position].
  const PolariscopeSoundBars({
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
  const PolariscopeSoundBars.recording(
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

  /// This part's style, over [PolariscopeThemeData.soundBarsStyle]: `fill` the
  /// bars that were heard, in place of the colours of strain, `edge` the
  /// others.
  ///
  /// Reads only `fill` and `edge`.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.soundBarsStyle], const {});
    final level = this.level;
    Widget paint(
      BuildContext context,
      RawSoundBarsDetails details,
    ) => CustomPaint(
      size: Size.infinite,
      painter: _BarsPainter(
        details,
        heard: layered.backgroundColor == null
            ? [for (var i = 0; i < 9; i++) strainColor(theme, 260 + 120.0 * i)]
            : [layered.backgroundColor!],
        ahead: layered.sideColor ?? c.inkFaint.withValues(alpha: .7),
        focus: c.key,
        corner: theme.shapes.small,
        direction: Directionality.of(context),
      ),
    );
    return level != null
        ? RawSoundBars.recording(
            level: level,
            semanticLabel: semanticLabel,
            barExtent: 7,
            height: 40,
            builder: paint,
          )
        : RawSoundBars(
            levels: levels,
            position: position,
            duration: duration,
            onSeek: onSeek,
            semanticLabel: semanticLabel,
            barExtent: 7,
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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(
    this.details, {
    required this.heard,
    required this.ahead,
    required this.focus,
    required this.corner,
    required this.direction,
  });

  final RawSoundBarsDetails details;

  /// The colours of a bar under load, from its middle out.
  final List<Color> heard;
  final Color ahead;
  final Color focus;
  final double corner;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final count = details.bars.length;
    if (count == 0) return;
    final whole = Offset.zero & size;
    final each = size.width / count;
    final clear = Paint()..color = ahead;
    final loaded = Paint()..color = heard.first;
    if (heard.length > 1) {
      loaded.shader = ui.Gradient.linear(
        whole.topCenter,
        whole.bottomCenter,
        [...heard.reversed, ...heard.skip(1)],
        [
          for (var i = 0; i < 2 * heard.length - 1; i++)
            i / (2 * heard.length - 2),
        ],
      );
    }
    canvas
      ..save()
      ..clipRect(whole.inflate(1));
    for (final (i, level) in details.bars.indexed) {
      final along = (i + .5 - details.shift) * each;
      final x = direction == TextDirection.rtl ? size.width - along : along;
      final tall = math.max(4.0, (size.height - 2) * level);
      RRect bar(double wide, double tall) => RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x, size.height / 2),
          width: wide,
          height: tall,
        ),
        Radius.circular(wide / 2),
      );
      final over = (details.played * count - i).clamp(0.0, 1.0);
      if (over < 1) canvas.drawRRect(bar(3, tall), clear);
      if (over > 0) {
        canvas.drawRRect(bar(4.5, math.max(4.5, tall * over)), loaded);
      }
    }
    canvas.restore();
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(whole.inflate(5), Radius.circular(corner)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = focus,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => true;
}
