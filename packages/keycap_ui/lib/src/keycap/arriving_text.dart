import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words are struck in one after another, and a small key in the accent's
/// colour stands after the last one until [done]. What has arrived never moves;
/// the last word waits until it is whole. Under Reduce Motion new words stand
/// there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// KeycapArrivingText('The first train leaves at ', done: false)
/// ```
class KeycapArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  KeycapArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const KeycapArrivingText.rich(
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

  /// This part's style, over [KeycapThemeData.arrivingTextStyle]: `iconColor`
  /// the small key's.
  ///
  /// Reads only `iconColor` and `motion`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final cap = theme.colors.accent;
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    final own = layered.iconColor;
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      oneByOne: true,
      motion:
          style?.motion ??
          theme.arrivingTextStyle?.motion ??
          const RawMotion.timed(duration: Duration(milliseconds: 70)),
      painter: _Typed(
        top: own ?? cap.top,
        front: own == null
            ? cap.front
            : Color.lerp(own, theme.colors.shadow, .35)!,
      ),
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}

// Words struck into their place, a small key after the last one.
@immutable
class _Typed extends RawArrivalPainter {
  const _Typed({required this.top, required this.front});

  final Color top;
  final Color front;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = arrival.presence.clamp(0.0, 1.0);
    if (there == 0) return;
    canvas
      ..save()
      ..translate(0, (1 - there) * arrival.box.height * .1);
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.ltr ? 1 : -1;
    final em = after.height / 1.45;
    final key = Rect.fromCenter(
      center: Offset(after.center.dx + way * em * .4, after.center.dy),
      width: em * .5,
      height: em * .56,
    );
    final round = Radius.circular(em * .13);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(key, round), Paint()..color = front)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(key.left, key.top, key.width, key.height - em * .12),
          round,
        ),
        Paint()..color = top,
      );
  }

  @override
  bool operator ==(Object other) =>
      other is _Typed && other.top == top && other.front == front;

  @override
  int get hashCode => Object.hash(top, front);
}
