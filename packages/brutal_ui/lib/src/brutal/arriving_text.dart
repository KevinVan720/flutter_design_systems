import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'theme.dart';

/// Text that is still being written, such as live captions. Give it the whole
/// text each time.
///
/// New words come as solid blocks that slide off the letters. The last word is
/// shown when it is whole. With Reduce Motion each is there at once.
///
/// Use one for each paragraph of a long text. A screen reader reads what is
/// there; say yourself when it starts and ends.
///
/// ```dart
/// BrutalArrivingText('The first train leaves at ', done: false)
/// ```
class BrutalArrivingText extends StatelessWidget {
  /// The whole [text] so far.
  BrutalArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The whole [span] so far, with several styles, links or small widgets.
  const BrutalArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// The whole text so far.
  final InlineSpan span;

  /// Whether the text is finished.
  final bool done;

  /// Whether the text it starts with is animated too, as for the next paragraph
  /// of a text that is still being written.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [BrutalThemeData.arrivingTextStyle].
  ///
  /// Uses only `motion`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          style?.motion ??
          theme.arrivingTextStyle?.motion ??
          theme.motion.overlay,
      painter: _InkBlocks(
        textStyle?.color ??
            DefaultTextStyle.of(context).style.color ??
            theme.colors.foreground,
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// Words as blocks of ink: a block runs out over the room they take, then slides
// off them the same way.
@immutable
class _InkBlocks extends RawArrivalPainter {
  const _InkBlocks(this.ink);

  final Color ink;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final box = arrival.box;
    final there = arrival.presence;
    final to = math.min(1.0, there * 2) * box.width;
    final gone = math.max(0.0, there * 2 - 1) * box.width;
    // The last sliver goes at once.
    final from = gone > box.width - 2 ? box.width : gone;
    final ltr = arrival.textDirection == TextDirection.ltr;
    Rect part(double from, double to, double inset) => Rect.fromLTRB(
      ltr ? box.left + from : box.right - to,
      box.top + inset,
      ltr ? box.left + to : box.right - from,
      box.bottom - inset,
    );
    if (from > 0) {
      canvas
        ..save()
        ..clipRect(part(0, from, 0));
      arrival.paint();
      canvas.restore();
    }
    if (from >= to) return;
    // As tall as the letters, so two lines' blocks don't meet.
    canvas.drawRect(part(from, to, box.height * .18), Paint()..color = ink);
  }

  @override
  bool operator ==(Object other) => other is _InkBlocks && other.ink == ink;

  @override
  int get hashCode => ink.hashCode;
}
