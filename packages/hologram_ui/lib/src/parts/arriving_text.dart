import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words are projected bright and cool to the colour of the text, and a thin
/// beam stands where the next ones come. What has arrived never moves; the last
/// word waits until it is whole. Under Reduce Motion new words stand there at
/// once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// HologramArrivingText('The first train leaves at ', done: false)
/// ```
class HologramArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  HologramArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const HologramArrivingText.rich(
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

  /// This part's style, over [HologramThemeData.arrivingTextStyle].
  ///
  /// Reads only `motion`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layered = RawStyleOf([style, theme.arrivingTextStyle], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion: layered.motion ?? theme.motion.travel,
      painter: _Cooling(
        beam: theme.colors.light,
        bright: theme.isNight ? theme.colors.core : theme.colors.light,
        bloom: theme.effects.bloom,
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}

// Words projected bright that cool to their own colour, and the beam that waits for the next.
class _Cooling extends RawArrivalPainter {
  const _Cooling({
    required this.beam,
    required this.bright,
    required this.bloom,
  });

  final Color beam;
  final Color bright;
  final double bloom;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final t = arrival.presence.clamp(0.0, 1.0);
    canvas.saveLayer(
      arrival.box.inflate(6),
      Paint()
        ..color = Color.fromRGBO(
          0,
          0,
          0,
          Curves.easeOut.transform(math.min(1, t * 2.5)),
        )
        ..colorFilter = ColorFilter.mode(
          bright.withValues(alpha: 1 - t),
          BlendMode.srcATop,
        ),
    );
    arrival.paint();
    canvas.restore();
  }

  @override
  void paintEnd(Canvas canvas, Rect after, TextDirection textDirection) {
    final x = textDirection == TextDirection.rtl
        ? after.right - 4
        : after.left + 4;
    final top = Offset(x, after.top + after.height * .14);
    final foot = Offset(x, after.bottom - after.height * .14);
    Paint line(double wide, double by) => Paint()
      ..color = beam.withValues(alpha: by)
      ..strokeWidth = wide
      ..strokeCap = StrokeCap.round;
    if (bloom > 0) {
      canvas.drawLine(top, foot, line(6, .2 * math.min(bloom, 1.5)));
    }
    canvas.drawLine(top, foot, line(1.75, 1));
  }

  @override
  bool operator ==(Object other) =>
      other is _Cooling &&
      other.beam == beam &&
      other.bright == bright &&
      other.bloom == bloom;

  @override
  int get hashCode => Object.hash(beam, bright, bloom);
}
