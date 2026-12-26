import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again.
/// New words glide
/// in along the line and clear. What has
/// arrived never moves; the last word waits until it is whole. Under Reduce
/// Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// FrostedArrivingText('The first train leaves at ', done: false)
/// ```
class FrostedArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  FrostedArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets
  /// in the line.
  const FrostedArrivingText.rich(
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

  /// Whether the words it starts with come in as well: the next paragraph of
  /// a text that is still being written.
  final bool isNew;

  /// The text's own style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over the theme's `components.arrivingText`.
  ///
  /// Reads only `motion`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final motion = context.frostedTheme.motion;
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          context.frostedTheme.components.arrivingText.motion ??
          RawMotion.timed(duration: motion.slow, curve: motion.curve),
      painter: const _Clearing(),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

// Words gliding the last of the way along the line as they clear.
class _Clearing extends RawArrivalPainter {
  const _Clearing();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = arrival.presence.clamp(0.0, 1.0);
    final toEnd = arrival.textDirection == TextDirection.ltr ? 1 : -1;
    canvas
      ..translate(toEnd * FrostedSpacing.s8 * (1 - there), 0)
      ..saveLayer(
        arrival.box.inflate(2),
        Paint()..color = Color.fromRGBO(0, 0, 0, there),
      );
    arrival.paint();
    canvas.restore();
  }
}
