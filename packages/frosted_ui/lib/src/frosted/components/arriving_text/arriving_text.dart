import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';

/// Text that is still being written, as captions or an answer. Give it the
/// whole text every time it grows: new words fade in, and the last one waits
/// until it is complete. Under Reduce Motion they appear at once.
///
/// Use one for each paragraph, so that only the last one is built again. A
/// screen reader reads what is there, so announce when the text begins and
/// ends.
///
/// ```dart
/// FrostedArrivingText('The first train leaves at ', done: false)
/// ```
class FrostedArrivingText extends StatelessWidget {
  /// The whole [text] so far.
  FrostedArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The whole [span] so far, with several styles, links or small widgets.
  const FrostedArrivingText.rich(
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

  /// Whether the first words fade in too, as for the next paragraph of a text
  /// that is being written.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [FrostedComponentThemes.arrivingText].
  ///
  /// Uses only `motion`.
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
