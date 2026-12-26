import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/steps.dart';
import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. Letters
/// come in short bursts, as they did over a modem, with an underscore cursor
/// after the last until [done]. What has arrived never moves; the last word
/// waits until it is whole. Under Reduce Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// RetroDesktopArrivingText('The first train leaves at ', done: false)
/// ```
class RetroDesktopArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  RetroDesktopArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const RetroDesktopArrivingText.rich(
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

  /// This part's style, over [RetroDesktopThemeData.arrivingTextTheme]:
  /// `foreground` the cursor.
  ///
  /// Reads only `foreground` and `motion`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      oneByOne: true,
      motion:
          style?.motion ??
          t.arrivingTextTheme.motion ??
          retroDesktopPace(
            t.motion.state,
            own: const Duration(milliseconds: 90),
          ),
      painter: _OverModem(
        RetroDesktopStyle.first(
              [style, t.arrivingTextTheme],
              (s) => s.foregroundColor,
              const {},
            ) ??
            textStyle?.color ??
            DefaultTextStyle.of(context).style.color ??
            t.colors.text,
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// Letters in bursts, the underscore after the last one.
@immutable
class _OverModem extends RawArrivalPainter {
  const _OverModem(this.color);

  final Color color;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final ltr = arrival.textDirection == TextDirection.ltr;
    // A burst is about two letters wide.
    final bursts = (box.width / (box.height * .7)).ceil();
    final written = box.width * retroDesktopStepped(arrival.presence, bursts);
    canvas
      ..save()
      ..clipRect(
        ltr
            ? Rect.fromLTWH(box.left, box.top, written, box.height)
            : Rect.fromLTWH(box.right - written, box.top, written, box.height),
      );
    arrival.paint();
    canvas.restore();
    _cursor(canvas, ltr ? box.left + written : box.right - written, box, ltr);
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) =>
      _cursor(canvas, after.left, after, textDirection == TextDirection.ltr);

  void _cursor(Canvas canvas, double x, Rect line, bool ltr) {
    final em = line.height / 1.4;
    final way = ltr ? 1 : -1;
    final near = x + way * em * .1;
    canvas.drawRect(
      Rect.fromPoints(
        Offset(near, line.center.dy + em * .38),
        Offset(near + way * em * .55, line.center.dy + em * .38 + 2),
      ),
      Paint()
        ..color = color
        ..isAntiAlias = false,
    );
  }

  @override
  bool operator ==(Object other) => other is _OverModem && other.color == color;

  @override
  int get hashCode => color.hashCode;
}
