import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'paint.dart';
import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words come up where they stand, and a small brass lozenge stands after the
/// last one until the text is [done]. What has arrived never moves; the last
/// word waits until it is whole. Under Reduce Motion new words stand there at
/// once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// LacquerArrivingText('The first train leaves at ', done: false)
/// ```
class LacquerArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  LacquerArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const LacquerArrivingText.rich(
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

  /// Whether the words it starts with come in as well: the next paragraph of a
  /// text that is still being written.
  final bool isNew;

  /// The text's own style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// This part's style, over [LacquerThemeData.arrivingTextStyle]: `foreground`
  /// the lozenge after the last word.
  ///
  /// Reads only `foreground` and `motion`.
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
