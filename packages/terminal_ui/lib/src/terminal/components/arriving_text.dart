import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../cursor.dart';
import '../primitives/control.dart';
import '../primitives/typed.dart';
import '../style.dart';
import '../theme.dart';

/// Text that is still being written, such as an answer or live captions: new
/// words are typed in.
///
/// Give it all the text so far each time. For a long text, use one for each
/// paragraph. Tell a screen reader yourself when it begins and ends.
///
/// ```dart
/// TermArrivingText('The first train leaves at ', done: false)
/// ```
class TermArrivingText extends StatelessWidget {
  /// All of [text] so far.
  TermArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// All of [span] so far, for text in several styles.
  const TermArrivingText.rich(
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

  /// Its style, over [TermComponentThemes.arrivingText].
  ///
  /// Uses only `motion`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          TermTheme.of(context).components.arrivingText?.motion ??
          termTypingOf(context),
      oneByOne: true,
      painter: _Typing(
        // One cursor in a text of many paragraphs: in the one being written.
        cursor: !done,
        cell: grid.cellWidth,
        color: theme.cursorColor,
        shape: theme.cursor.shape,
        stroke: termStrokeWidth(theme, grid),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(
        DiagnosticsProperty<TextStyle>(
          'textStyle',
          textStyle,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('done', value: done, ifFalse: 'arriving'))
      ..add(FlagProperty('isNew', value: isNew, ifTrue: 'new'))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// Words typed cell by cell, the cursor on the next cell.
@immutable
class _Typing extends RawArrivalPainter {
  const _Typing({
    required this.cursor,
    required this.cell,
    required this.color,
    required this.shape,
    required this.stroke,
  });

  final bool cursor;
  final double cell;
  final Color color;
  final TermCursorShape shape;
  final double stroke;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final ltr = arrival.textDirection == TextDirection.ltr;
    final cells = (box.width / cell).round();
    final written = (arrival.presence * cells).floor() * cell;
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
    if (!cursor) return;
    termPaintCursorShape(
      canvas,
      Rect.fromLTWH(ltr ? x : x - cell, line.top, cell, line.height),
      shape,
      Paint()..color = color,
      width: stroke,
      rtl: !ltr,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _Typing &&
      other.cursor == cursor &&
      other.cell == cell &&
      other.color == color &&
      other.shape == shape &&
      other.stroke == stroke;

  @override
  int get hashCode => Object.hash(cursor, cell, color, shape, stroke);
}
