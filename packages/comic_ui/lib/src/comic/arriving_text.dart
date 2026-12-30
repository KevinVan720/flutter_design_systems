import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// A text that is still being written, such as live captions or an answer. Give
/// it the whole text so far each time; new words appear one after another.
///
/// Use one for every paragraph, so that a long text stays fast. A screen reader
/// isn't told about new words; announce the start and the end yourself.
///
/// ```dart
/// ComicArrivingText('The first train leaves at ', done: false)
/// ```
class ComicArrivingText extends StatelessWidget {
  /// The [text] so far.
  ComicArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The [span] so far, with styles and links.
  const ComicArrivingText.rich(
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

  /// Whether the first words appear one after another too, for a paragraph that
  /// follows another.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [ComicComponentThemes.arrivingTextStyle].
  ///
  /// Uses only `motion`.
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
