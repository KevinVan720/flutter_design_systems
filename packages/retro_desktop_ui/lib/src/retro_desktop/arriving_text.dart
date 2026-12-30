import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/steps.dart';
import 'theme.dart';

/// Text that arrives little by little, such as captions or an answer that is
/// being written.
///
/// Give it all the text so far each time, and set [done] at the end. For a long
/// text use one of these for each paragraph. A screen reader reads what has
/// arrived; tell it yourself when the text begins and ends.
///
/// ```dart
/// RetroDesktopArrivingText('The first train leaves at ', done: false)
/// ```
class RetroDesktopArrivingText extends StatelessWidget {
  /// Shows [text], which is all of it so far.
  RetroDesktopArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], which is all of it so far, for text with several styles or
  /// links.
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

  /// Whether the text is complete.
  final bool done;

  /// Whether its beginning is typed in too, as in the next paragraph of such a
  /// text.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [RetroDesktopThemeData.arrivingTextTheme].
  /// `foregroundColor` is that of the cursor.
  ///
  /// Uses only `foregroundColor` and `motion`.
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
