import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words come on in amber and cool to the colour of the text, and a small lamp
/// burns after the last one until [done]. What has arrived never moves; the
/// last word waits until it is whole. Under Reduce Motion new words stand there
/// at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// StudioArrivingText('The first train leaves at ', done: false)
/// ```
class StudioArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  StudioArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const StudioArrivingText.rich(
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

  /// This part's style, over [StudioComponentThemes.arrivingText]: `iconColor`
  /// the light the words come on in, and the lamp.
  ///
  /// Reads only `iconColor` and `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([
      style,
      theme.components.arrivingText,
    ], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          theme.components.arrivingText?.motion ??
          const RawMotion.spring(dampingRatio: 1, stiffness: 160),
      painter: _ComingOn(layered.iconColor ?? theme.colors.indicator),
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}

// Words that come on in the lamp's light and cool to their own colour, the lamp
// after the last one.
@immutable
class _ComingOn extends RawArrivalPainter {
  const _ComingOn(this.lamp);

  final Color lamp;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = arrival.presence.clamp(0.0, 1.0);
    final area = arrival.box.inflate(arrival.box.height);
    canvas.saveLayer(
      area,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, math.min(1, there * 3))
        ..colorFilter = ColorFilter.mode(
          lamp.withValues(alpha: 1 - there),
          BlendMode.srcATop,
        ),
    );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.ltr ? 1 : -1;
    final em = after.height / 1.45;
    final centre = Offset(after.center.dx + way * em * .42, after.center.dy);
    canvas
      ..drawCircle(
        centre,
        em * .3,
        Paint()
          ..color = lamp.withValues(alpha: lamp.a * .4)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, em * .14),
      )
      ..drawCircle(centre, em * .17, Paint()..color = lamp);
  }

  @override
  bool operator ==(Object other) => other is _ComingOn && other.lamp == lamp;

  @override
  int get hashCode => lamp.hashCode;
}
