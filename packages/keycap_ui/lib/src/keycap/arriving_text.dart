import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written, such as live captions or an answer. Give
/// it all the text so far each time. New words fade in, and the last word waits
/// until it is complete. With Reduce Motion new words appear at once.
///
/// It is for one paragraph; for a long text use a list of them. A screen reader
/// reads what has arrived. Tell it yourself when the text begins and ends.
///
/// ```dart
/// KeycapArrivingText('The first train leaves at ', done: false)
/// ```
class KeycapArrivingText extends StatelessWidget {
  /// Shows [text], all of it so far.
  KeycapArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], all of it so far, with several styles, links or widgets in
  /// it.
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

  /// Whether no more text will come.
  final bool done;

  /// Whether the text it starts with fades in too, such as for the next
  /// paragraph of an answer.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// The style; it overrides [KeycapThemeData.arrivingTextStyle]. `iconColor`
  /// is for the small mark after the last word. Uses only `iconColor` and
  /// `motion`.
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
