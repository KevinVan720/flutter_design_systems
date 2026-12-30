import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written, such as live captions or an answer. Give
/// it all the text so far each time. New words appear with a small move, and
/// the last word waits until it is complete. With Reduce Motion they appear at
/// once.
///
/// It is for one paragraph; for a long text, use a list of them. A screen
/// reader reads what is there, but you have to tell it when the text begins and
/// ends.
///
/// ```dart
/// ClayArrivingText('The first train leaves at ', done: false)
/// ```
class ClayArrivingText extends StatelessWidget {
  /// Shows [text], all of it so far.
  ClayArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], all of it so far, with several styles, links or widgets in
  /// it.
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

  /// Whether no more text will come.
  final bool done;

  /// Whether the text it starts with fades in too, such as for the next
  /// paragraph of an answer.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// The style; it overrides [ClayThemeData.arrivingTextStyle]. Uses only
  /// `motion`.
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
