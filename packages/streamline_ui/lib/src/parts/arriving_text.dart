import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';

/// Text that is still being written, as live captions, dictation or an answer
/// from a model. Give it all of the text so far each time. New words slide in,
/// and three short lines stand where the next ones will come. Text that has
/// arrived doesn't move, and the last word waits until it is complete. With
/// Reduce Motion new words show at once.
///
/// It takes one paragraph: put a long text in a list of them, where only the
/// last one is laid out anew. A screen reader reads what has arrived; announce
/// the beginning and the end yourself.
///
/// ```dart
/// StreamlineArrivingText('The first train leaves at ', done: false)
/// ```
class StreamlineArrivingText extends StatelessWidget {
  /// Shows [text], all of it so far.
  StreamlineArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// Shows [span], all of it so far, with text in several styles, links and
  /// small widgets in the line.
  const StreamlineArrivingText.rich(
    this.span, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  });

  /// All of the text so far.
  final InlineSpan span;

  /// Whether the text is complete.
  final bool done;

  /// Whether the first words slide in too, as for the next paragraph of a text
  /// that is still being written.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [StreamlineThemeData.arrivingTextStyle]. Uses only
  /// `motion`.
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          layered.motion ??
          RawMotion.timed(
            duration: theme.motion.release,
            curve: Curves.easeInOut,
          ),
      painter: _RunningIn(
        theme.colors.inkSoft,
        lines: theme.effects.ornament ? 3 : 1,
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// Words that run in to their place, and the speed lines of the ones to come.
class _RunningIn extends RawArrivalPainter {
  const _RunningIn(this.color, {required this.lines});

  final Color color;
  final int lines;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final t = Curves.easeOutCubic.transform(arrival.presence.clamp(0.0, 1.0));
    canvas
      ..saveLayer(
        arrival.box.inflate(16),
        Paint()..color = Color.fromRGBO(0, 0, 0, t),
      )
      ..translate(
        (1 - t) * (arrival.textDirection == TextDirection.rtl ? -10 : 10),
        0,
      );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final away = textDirection == TextDirection.rtl ? -1.0 : 1.0;
    final x = textDirection == TextDirection.rtl ? after.right : after.left;
    final line = Paint()
      ..color = color
      ..strokeWidth = after.height * .07
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < lines; i++) {
      final y = after.center.dy + (i - (lines - 1) / 2) * after.height * .19;
      final long = after.height * (.62 - .16 * i);
      canvas.drawLine(
        Offset(x + away * 4, y),
        Offset(x + away * (4 + long), y),
        line,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _RunningIn && other.color == color && other.lines == lines;

  @override
  int get hashCode => Object.hash(color, lines);
}
