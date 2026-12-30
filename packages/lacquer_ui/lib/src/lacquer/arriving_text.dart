import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'paint.dart';
import 'theme.dart';

/// A text that is still being written, such as live captions or an answer. Give
/// it the whole text so far each time; new words fade in.
///
/// Use one for every paragraph, so that a long text stays fast. A screen reader
/// isn't told about new words; announce the start and the end yourself.
///
/// ```dart
/// LacquerArrivingText('The first train leaves at ', done: false)
/// ```
class LacquerArrivingText extends StatelessWidget {
  /// The [text] so far.
  LacquerArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The [span] so far, with styles and links.
  const LacquerArrivingText.rich(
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

  /// Its style, over [LacquerThemeData.arrivingTextStyle].
  ///
  /// Uses only `foregroundColor` and `motion`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion: layered.motion ?? theme.motion.panel,
      painter: _ComingUp(layered.foregroundColor ?? theme.colors.accent),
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
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

// Words that come up where they stand, and the lozenge after the last one.
class _ComingUp extends RawArrivalPainter {
  const _ComingUp(this.brass);

  final Color brass;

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
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.rtl ? -1 : 1;
    canvas.drawPath(
      lacquerLozengePath(
        after.centerLeft + Offset(way * after.height * .34, after.height * .06),
        Size.square(after.height * .34),
      ),
      Paint()..color = brass,
    );
  }

  @override
  bool operator ==(Object other) => other is _ComingUp && other.brass == brass;

  @override
  int get hashCode => brass.hashCode;
}
