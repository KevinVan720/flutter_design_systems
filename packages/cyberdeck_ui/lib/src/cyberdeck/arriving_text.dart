import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. The
/// letters come behind a cursor block, which waits after the last word until
/// [done]. What has arrived never moves; the last word waits until it is whole.
/// Under Reduce Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// CyberdeckArrivingText('The first train leaves at ', done: false)
/// ```
class CyberdeckArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  CyberdeckArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const CyberdeckArrivingText.rich(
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

  /// This part's style, over [CyberdeckThemeData.arrivingTextStyle]:
  /// `foreground` the cursor.
  ///
  /// Reads only `foreground` and `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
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
          theme.motion.toggle,
      painter: _BehindCursor(
        layered.foregroundColor ??
            (c.brightness == Brightness.dark ? c.fill : c.fillEdge),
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

// Letters as far as the cursor block has come.
@immutable
class _BehindCursor extends RawArrivalPainter {
  const _BehindCursor(this.color);

  final Color color;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final ltr = arrival.textDirection == TextDirection.ltr;
    final written = box.width * arrival.presence.clamp(0, 1);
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

  // A block with its far lower corner cut.
  void _cursor(Canvas canvas, double x, Rect line, bool ltr) {
    final em = line.height / 1.45;
    final way = ltr ? 1 : -1;
    final near = x + way * em * .1, far = near + way * em * .5;
    final top = line.center.dy - em * .5, foot = line.center.dy + em * .5;
    canvas.drawPath(
      Path()..addPolygon([
        Offset(near, top),
        Offset(far, top),
        Offset(far, foot - em * .22),
        Offset(far - way * em * .22, foot),
        Offset(near, foot),
      ], true),
      Paint()..color = color,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _BehindCursor && other.color == color;

  @override
  int get hashCode => color.hashCode;
}
