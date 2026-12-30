import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written, such as an answer or live captions: pass
/// all of it each time it grows. New words appear in the accent colour, with a
/// mark after the last one until [done]. With Reduce Motion on, they appear at
/// once.
///
/// Use one for each paragraph and set [isNew] on those that follow; only the
/// last one costs anything as it grows. A screen reader reads what is there, so
/// announce yourself when the text starts and ends.
///
/// ```dart
/// GlossArrivingText('The first train leaves at ', done: false)
/// ```
class GlossArrivingText extends StatelessWidget {
  /// [text] as far as it has been written.
  GlossArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span] as far as it has been written, for several styles, links or small
  /// widgets.
  const GlossArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// The text so far.
  final InlineSpan span;

  /// Whether the text is complete.
  final bool done;

  /// Whether the text it starts with appears as new, as in the next paragraph
  /// of an answer still being written.
  final bool isNew;

  /// The text's style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [GlossThemeData.arrivingTextStyle]: `iconColor` is the
  /// colour of new words and the mark.
  ///
  /// Uses only `iconColor` and `motion`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    final gel = layered.iconColor;
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          theme.arrivingTextStyle?.motion ??
          const RawMotion.spring(dampingRatio: 1, stiffness: 160),
      painter: _WellingUp(
        ink: gel ?? c.jadeText,
        top: gel ?? c.jadeTop,
        foot: gel ?? c.jade,
        shine: c.onJade,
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

// Words that well up in the colour of the gel and dry to their own, a drop of it
// after the last one.
@immutable
class _WellingUp extends RawArrivalPainter {
  const _WellingUp({
    required this.ink,
    required this.top,
    required this.foot,
    required this.shine,
  });

  final Color ink;
  final Color top;
  final Color foot;
  final Color shine;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = arrival.presence.clamp(0.0, 1.0);
    canvas.saveLayer(
      arrival.box.inflate(arrival.box.height),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, math.min(1, there * 2))
        ..colorFilter = ColorFilter.mode(
          ink.withValues(alpha: 1 - there),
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
    final drop = Rect.fromCircle(
      center: Offset(after.center.dx + way * em * .42, after.center.dy),
      radius: em * .22,
    );
    canvas
      ..drawOval(
        drop,
        Paint()
          ..shader = RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, foot],
          ).createShader(drop),
      )
      // The light the drop catches on its crown.
      ..drawOval(
        Rect.fromCenter(
          center: drop.center.translate(0, -drop.height * .24),
          width: drop.width * .5,
          height: drop.height * .26,
        ),
        Paint()..color = shine.withValues(alpha: .6),
      );
  }

  @override
  bool operator ==(Object other) =>
      other is _WellingUp &&
      other.ink == ink &&
      other.top == top &&
      other.foot == foot &&
      other.shine == shine;

  @override
  int get hashCode => Object.hash(ink, top, foot, shine);
}
