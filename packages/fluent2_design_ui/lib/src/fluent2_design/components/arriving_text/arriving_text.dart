import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/timed.dart';
import '../../theme.dart';

/// Text that is still being written, such as the answer of an assistant or live
/// captions. Give it the whole text so far each time; new words fade in.
///
/// Use one for each paragraph, so that only the last one has to be laid out
/// again.
///
/// ```dart
/// Fluent2ArrivingText('The first train leaves at ', done: false)
/// ```
class Fluent2ArrivingText extends StatelessWidget {
  /// Shows [text], the whole text so far.
  Fluent2ArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], the whole text so far, which can have several styles.
  const Fluent2ArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// The whole text so far.
  final InlineSpan span;

  /// Whether the text is complete. Until then the last word is held back, as it
  /// may not be whole.
  final bool done;

  /// Whether the first words fade in too, as for the next paragraph of the same
  /// text.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [Fluent2ComponentThemes.arrivingText].
  ///
  /// Uses only `motion`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => RawArrivingText(
    span,
    done: done,
    isNew: isNew,
    style: textStyle,
    motion:
        style?.motion ??
        context.fluent2Theme.components.arrivingText.motion ??
        fluent2Timed(
          context.fluent2Theme.motion.slow,
          context.fluent2Theme.motion.decelerateMin,
        ),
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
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
