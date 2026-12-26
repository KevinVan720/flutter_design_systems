import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words are lettered in one after another, each landing on the line; while it
/// waits for more, three dots stand after the last one. What has arrived never
/// moves; the last word waits until it is whole. Under Reduce Motion new words
/// stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// ComicArrivingText('The first train leaves at ', done: false)
/// ```
class ComicArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  ComicArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const ComicArrivingText.rich(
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

  /// This part's style, over [ComicComponentThemes.arrivingTextStyle].
  ///
  /// Reads only `motion`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          t.components.arrivingTextStyle.motion ??
          RawMotion.timed(duration: t.motion.state, curve: Curves.linear),
      painter: _Lettering(
        ink:
            textStyle?.color ??
            DefaultTextStyle.of(context).style.color ??
            t.colors.text,
        curve: t.motion.enter,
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// Words lettered in one after another: each comes down on the line and settles.
// An unfinished balloon ends in three dots.
@immutable
class _Lettering extends RawArrivalPainter {
  const _Lettering({required this.ink, required this.curve});

  final Color ink;
  final Curve curve;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final scale = comicLandingScale(
      curve.transform(arrival.presence.clamp(0, 1)),
      box.size,
    );
    canvas
      ..save()
      ..translate(box.center.dx, box.center.dy)
      ..scale(scale)
      ..translate(-box.center.dx, -box.center.dy);
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.ltr ? 1 : -1;
    final em = after.height / 1.45;
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(
          after.center.dx + way * em * (.2 + .3 * i),
          after.top + after.height * .7,
        ),
        em * .085,
        Paint()..color = ink,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _Lettering && other.ink == ink && other.curve == curve;

  @override
  int get hashCode => Object.hash(ink, curve);
}
