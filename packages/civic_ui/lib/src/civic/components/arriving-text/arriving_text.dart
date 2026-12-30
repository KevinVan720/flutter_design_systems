import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// A text that is still being written, such as live captions or an answer. Give
/// it the whole text so far each time; new words fade in.
///
/// Use one for every paragraph, so that a long text stays fast. A screen reader
/// isn't told about new words; announce the start and the end yourself.
///
/// ```dart
/// CivicArrivingText('The first train leaves at ', done: false)
/// ```
class CivicArrivingText extends StatelessWidget {
  /// The [text] so far.
  CivicArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The [span] so far, with styles and links.
  const CivicArrivingText.rich(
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

  /// Whether the first words fade in too, for a paragraph that follows another.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [CivicThemeData.arrivingTextStyle].
  ///
  /// Uses only `motion`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) => RawArrivingText(
    span,
    done: done,
    isNew: isNew,
    style: textStyle,
    motion:
        style?.motion ??
        context.civicTheme.arrivingTextStyle?.motion ??
        context.civicTheme.motion.panel,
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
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
