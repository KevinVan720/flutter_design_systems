import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'theme.dart';

/// Text that is still being written, such as live captions or an answer. Give
/// it all the text so far each time. New words fade in, and the last word waits
/// until it is complete. With Reduce Motion new words appear at once.
///
/// It is for one paragraph; for a long text use a list of them. A screen reader
/// reads what has arrived. Tell it yourself when the text begins and ends.
///
/// ```dart
/// NeumorphicArrivingText('The first train leaves at ', done: false)
/// ```
class NeumorphicArrivingText extends StatelessWidget {
  /// Shows [text], all of it so far.
  NeumorphicArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], all of it so far, with several styles, links or widgets in
  /// it.
  const NeumorphicArrivingText.rich(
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

  /// The style; it overrides [NeumorphicThemeData.arrivingTextStyle]. Uses only
  /// `motion`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          layered.motion ??
          RawMotion.timed(
            duration: theme.motion.travel,
            curve: theme.motion.standard,
          ),
      painter: const _FromTheSurface(),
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

class _FromTheSurface extends RawArrivalPainter {
  const _FromTheSurface();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    canvas.saveLayer(
      arrival.box.inflate(6),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, arrival.presence.clamp(0.0, 1.0)),
    );
    arrival.paint();
    canvas.restore();
  }

  @override
  bool operator ==(Object other) => other is _FromTheSurface;

  @override
  int get hashCode => (_FromTheSurface).hashCode;
}
