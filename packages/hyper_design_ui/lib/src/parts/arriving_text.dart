import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A text that is still being written, such as an answer of an assistant or
/// live captions. Give it the whole text each time.
///
/// The last word waits until it is whole. Use one for each paragraph of a long
/// text. A screen reader reads all that has arrived; tell it yourself when the
/// text starts and ends.
///
/// ```dart
/// HyperArrivingText('The first train leaves at ', done: false)
/// ```
///
/// {@category Display}
class HyperArrivingText extends StatelessWidget {
  /// The text [text] so far.
  HyperArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The text [span] so far, with styles, links or widgets in it.
  const HyperArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// The whole text so far.
  final InlineSpan span;

  /// Whether the text is complete.
  final bool done;

  /// Whether the text it starts with appears word by word too, as for the next
  /// paragraph of the same text.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [HyperThemeData.arrivingTextStyle]. Uses only
  /// [RawStyle.motion], for how words appear.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).arrivingTextStyle,
    ], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          part.look.motion ??
          const RawMotion.timed(duration: Duration(milliseconds: 420)),
      painter: const _Clearing(),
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// Words that go from nothing to ink in their place.
@immutable
class _Clearing extends RawArrivalPainter {
  const _Clearing();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = Curves.easeOut.transform(arrival.presence.clamp(0.0, 1.0));
    canvas.saveLayer(
      arrival.box.inflate(2),
      Paint()..color = Color.fromRGBO(0, 0, 0, there),
    );
    arrival.paint();
    canvas.restore();
  }

  @override
  bool operator ==(Object other) => other is _Clearing;

  @override
  int get hashCode => 0;
}
