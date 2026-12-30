import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/drawn.dart';
import 'pencil.dart';
import 'theme.dart';

/// Text that is still being written, such as live captions or an answer. Give it all the text so far each time. New
/// words are drawn in, and a short line after the last one shows that more will come, until [done] is true. With Reduce
/// Motion new words appear at once.
///
/// It is for one paragraph; for a long text use a list of them. A screen reader reads what has arrived. Tell it
/// yourself when the text begins and ends.
///
/// ```dart
/// SketchArrivingText('The first train leaves at ', done: false)
/// ```
///
/// {@category Lists and data}
class SketchArrivingText extends StatelessWidget {
  /// Shows [text], all of it so far.
  SketchArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], all of it so far, with several styles, links or widgets in it.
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

  /// Whether no more text will come.
  final bool done;

  /// Whether the text it starts with is drawn in too, such as for the next paragraph of an answer.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// The style; it overrides [SketchThemeData.arrivingTextStyle]. Uses only `foregroundColor`, for the line after the
  /// last word, and `motion`.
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
