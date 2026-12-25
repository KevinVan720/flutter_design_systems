import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words well up in jade and dry to the colour of the text, and a drop of gel
/// stands after the last one until [done]. What has arrived never moves; the
/// last word waits until it is whole. Under Reduce Motion new words stand there
/// at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// GlossArrivingText('The first train leaves at ', done: false)
/// ```
class GlossArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  GlossArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const GlossArrivingText.rich(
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

  /// This part's style, over [GlossThemeData.arrivingTextStyle]: `iconColor`
  /// the colour the words well up in, and the drop.
  ///
  /// Reads only `iconColor` and `motion`.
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
          ..shader = LinearGradient(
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
