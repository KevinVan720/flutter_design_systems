import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again.
/// New words
/// swell up out of the page and settle. What has
/// arrived never moves; the last word waits until it is whole. Under Reduce
/// Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// ClayArrivingText('The first train leaves at ', done: false)
/// ```
class ClayArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  ClayArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets
  /// in the line.
  const ClayArrivingText.rich(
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

  /// This part's style, over [ClayThemeData.arrivingTextStyle].
  ///
  /// Reads only `motion`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawArrivingText(
    span,
    done: done,
    isNew: isNew,
    style: textStyle,
    motion:
        style?.motion ??
        ClayTheme.of(context).arrivingTextStyle?.motion ??
        ClayTheme.of(context).motion.panel,
    painter: const _Swelling(),
  );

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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

// Words swelling up from under the page.
class _Swelling extends RawArrivalPainter {
  const _Swelling();

  static const Curve _showing = Interval(0, 0.5);

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final risen = arrival.presence;
    final scale = 0.7 + 0.3 * risen;
    canvas
      ..translate(box.center.dx, box.bottom)
      ..scale(scale)
      ..translate(-box.center.dx, -box.bottom)
      ..saveLayer(
        box.inflate(2),
        Paint()
          ..color = Color.fromRGBO(
            0,
            0,
            0,
            _showing.transform(risen.clamp(0.0, 1.0)),
          ),
      );
    arrival.paint();
    canvas.restore();
  }
}
