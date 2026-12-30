import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../style.dart';
import '../../theme.dart';

/// Text that is still being written, such as live captions: new words fade in.
///
/// Give it all the text so far each time. For a long text, use one of these for
/// each paragraph.
///
/// ```dart
/// LedgerArrivingText('The first train leaves at ', done: false)
/// ```
class LedgerArrivingText extends StatelessWidget {
  /// [text], as far as it is written.
  LedgerArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], as far as it is written, for several styles, links or small
  /// widgets.
  const LedgerArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// All the text so far.
  final InlineSpan span;

  /// Whether the text is complete.
  final bool done;

  /// Whether the text it starts with fades in too, as for a new paragraph.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [LedgerComponentThemes.arrivingText].
  ///
  /// Uses only `motion`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) => RawArrivingText(
    span,
    done: done,
    isNew: isNew,
    style: textStyle,
    motion:
        style?.motion ??
        context.ledgerTheme.components.arrivingText?.motion ??
        context.ledgerTheme.motion.slow,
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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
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
