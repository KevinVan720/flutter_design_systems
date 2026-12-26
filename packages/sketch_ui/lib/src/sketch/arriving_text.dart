import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/drawn.dart';
import 'pencil.dart';
import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation while someone speaks. Give it all the text
/// so far, again and again. New words are written in one after another, and a short pencil stroke waits after the last
/// one until the text is [done]. What has arrived never moves; the last word waits until it is whole. Under Reduce
/// Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of them, and only the last one costs anything
/// as it grows. A screen reader reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// SketchArrivingText('The first train leaves at ', done: false)
/// ```
///
/// {@category Lists and data}
class SketchArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  SketchArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in the line.
  const SketchArrivingText.rich(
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

  /// Whether the words it starts with come in as well: the next paragraph of a text that is still being written.
  final bool isNew;

  /// The text's own style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over [SketchThemeData.arrivingTextStyle]: `foregroundColor` the stroke that waits after the last
  /// word.
  ///
  /// Reads only `foreground` and `motion`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final own = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion: own.motion ?? theme.motion.panel,
      painter: _Writing(
        own.foregroundColor ?? theme.colors.accent,
        theme.effects.line,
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// Words written in behind the pencil, and its stroke after the last one.
class _Writing extends RawArrivalPainter {
  const _Writing(this.pencil, this.roughness);

  final Color pencil;
  final double roughness;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    canvas.clipPath(
      sketchWrittenPart(
        arrival.box,
        arrival.presence.clamp(0.0, 1.0),
        direction: arrival.textDirection,
        roughness: roughness,
      ),
    );
    arrival.paint();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.rtl ? -1 : 1;
    final y = after.top + after.height * 0.74;
    final x = after.left + way * after.height * 0.16;
    final stroke = Path();
    SketchPencil.stroke(
      stroke,
      SketchRandom(0x7469),
      Offset(x, y),
      Offset(x + way * after.height * 0.42, y - 1),
      0.8 * roughness,
      0,
    );
    canvas.drawPath(
      stroke,
      Paint()
        ..color = pencil
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _Writing &&
      other.pencil == pencil &&
      other.roughness == roughness;

  @override
  int get hashCode => Object.hash(pencil, roughness);
}
