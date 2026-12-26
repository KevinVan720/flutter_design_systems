import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words come into sight behind a needle in the signal's colour, which stands
/// after the last one until [done]. What has arrived never moves; the last word
/// waits until it is whole. Under Reduce Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// ApplianceArrivingText('The first train leaves at ', done: false)
/// ```
class ApplianceArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  ApplianceArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const ApplianceArrivingText.rich(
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

  /// This part's style, over [ApplianceThemeData.arrivingTextStyle]:
  /// `iconColor` the needle's.
  ///
  /// Reads only `iconColor` and `motion`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      oneByOne: true,
      motion:
          style?.motion ??
          theme.arrivingTextStyle?.motion ??
          const RawMotion.timed(duration: Duration(milliseconds: 90)),
      painter: _BehindTheNeedle(layered.iconColor ?? theme.colors.signal),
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

// Words uncovered from their start by a tuner's needle, which stands after the
// last one.
@immutable
class _BehindTheNeedle extends RawArrivalPainter {
  const _BehindTheNeedle(this.needle);

  final Color needle;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final there = box.width * arrival.presence.clamp(0, 1);
    canvas
      ..save()
      ..clipRect(
        arrival.textDirection == TextDirection.rtl
            ? Rect.fromLTRB(
                box.right - there,
                box.top - box.height,
                box.right + 2,
                box.bottom + box.height,
              )
            : Rect.fromLTRB(
                box.left - 2,
                box.top - box.height,
                box.left + there,
                box.bottom + box.height,
              ),
      );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final way = textDirection == TextDirection.ltr ? 1 : -1;
    final em = after.height / 1.45;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(after.center.dx + way * em * .18, after.center.dy),
          width: em * .14,
          height: em * 1.1,
        ),
        Radius.circular(em * .07),
      ),
      Paint()..color = needle,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _BehindTheNeedle && other.needle == needle;

  @override
  int get hashCode => needle.hashCode;
}
