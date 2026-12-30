import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// A text that is still being written, such as an answer or live captions. Give
/// it all the text so far each time; new words fade in.
///
/// Use one for each paragraph. A screen reader reads what is there, so tell it
/// once when the text begins and once when it ends.
///
/// ```dart
/// CarbonArrivingText('The first train leaves at ', done: false)
/// ```
///
/// {@category Lists and data}
class CarbonArrivingText extends StatelessWidget {
  /// A text with `text` so far.
  CarbonArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// A text with [span] so far, with several styles or links.
  const CarbonArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// All the text so far.
  final InlineSpan span;

  /// Whether the text is complete. Until then the last word waits.
  final bool done;

  /// Whether the first words fade in too, as in the next paragraph of a text.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [CarbonThemeData.arrivingTextStyle].
  ///
  /// Uses only `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) => RawArrivingText(
    span,
    done: done,
    isNew: isNew,
    style: textStyle,
    motion:
        style?.motion ??
        context.carbonTheme.arrivingTextStyle?.motion ??
        context.carbonTheme.motion.page,
    painter: const _FadingIn(),
  );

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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

// Words fading in where they stand.
class _FadingIn extends RawArrivalPainter {
  const _FadingIn();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = arrival.presence.clamp(0.0, 1.0);
    canvas.saveLayer(
      arrival.box.inflate(2),
      Paint()..color = Color.fromRGBO(0, 0, 0, there),
    );
    arrival.paint();
    canvas.restore();
  }
}
