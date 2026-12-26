import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../theme/fonts.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words are written letter by letter, as in a game's dialogue, and a small
/// triangle blinks after the last until the text is done. What has arrived
/// never moves; the last word waits until it is whole. Under Reduce Motion new
/// words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// PixelArrivingText('The first train leaves at ', done: false)
/// ```
class PixelArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  PixelArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const PixelArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// All the text so far.
  final InlineSpan span;

  /// Whether nothing more will come.
  final bool done;

  /// Whether the words it starts with come in as well: the next paragraph of a
  /// text that is still being written.
  final bool isNew;

  /// The text's own style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over [PixelThemeData.arrivingTextStyle].
  ///
  /// Reads only `motion`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return PixelDeviceBox(
      style: textStyle,
      child: _Blinking(
        running: !done,
        motion: theme.motion,
        builder: (context, shown) => RawArrivingText(
          span,
          done: done,
          isNew: isNew,
          style: textStyle,
          motion:
              layered.motion ??
              RawMotion.timed(duration: theme.motion.frames(3)),
          painter: _Typing(
            PixelGrid.of(context).unit,
            shown ? theme.colors.text : null,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>('style', style, defaultValue: null),
      );
  }
}

// Whether the triangle shows: four frames on, four off, and always under Reduce Motion.
class _Blinking extends StatefulWidget {
  const _Blinking({
    required this.running,
    required this.motion,
    required this.builder,
  });

  final bool running;
  final PixelMotion motion;
  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<_Blinking> createState() => _BlinkingState();
}

class _BlinkingState extends State<_Blinking>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: widget.motion.frames(8),
  )..addListener(_step);
  bool _shown = true;

  void _step() {
    final shown = _beat.value < .5;
    if (shown != _shown) setState(() => _shown = shown);
  }

  void _run() {
    if (widget.running && !PixelMotion.reducedIn(context)) {
      if (!_beat.isAnimating) _beat.repeat();
    } else {
      _beat.stop();
      _shown = true;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(_Blinking old) {
    super.didUpdateWidget(old);
    _beat.duration = widget.motion.frames(8);
    _run();
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.running && _shown);
}

// Words written letter by letter, and the triangle after them in [mark].
class _Typing extends RawArrivalPainter {
  const _Typing(this.unit, this.mark);

  /// An art pixel, in the units the words are laid out in.
  final double unit;
  final Color? mark;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box.inflate(3 * unit);
    final wide =
        (box.width * arrival.presence.clamp(0.0, 1.0) / unit).ceil() * unit;
    canvas
      ..save()
      ..clipRect(
        arrival.textDirection == TextDirection.rtl
            ? Rect.fromLTRB(box.right - wide, box.top, box.right, box.bottom)
            : Rect.fromLTRB(box.left, box.top, box.left + wide, box.bottom),
        doAntiAlias: false,
      );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final color = mark;
    if (color == null) return;
    // As many pixels to a dot of it as the letters have to one of theirs.
    final dot =
        math.max(1, (after.height / unit / PixelFace.ten.line).floor()) * unit;
    final x = textDirection == TextDirection.rtl
        ? after.right - 7 * dot
        : after.left + 2 * dot;
    final left = (x / unit).round() * unit;
    final top = ((after.center.dy + dot) / unit).round() * unit;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = false;
    for (var row = 0; row < 3; row++) {
      canvas.drawRect(
        Rect.fromLTWH(
          left + row * dot,
          top + row * dot,
          (5 - 2 * row) * dot,
          dot,
        ),
        paint,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _Typing && other.unit == unit && other.mark == mark;

  @override
  int get hashCode => Object.hash(unit, mark);
}
