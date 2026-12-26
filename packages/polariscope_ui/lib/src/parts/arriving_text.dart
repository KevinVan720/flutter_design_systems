import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/strain.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words come in the colours of strained plastic and settle to the colour of
/// the text. What has arrived never moves; the last word waits until it is
/// whole. Under Reduce Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// PolariscopeArrivingText('The first train leaves at ', done: false)
/// ```
class PolariscopeArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  PolariscopeArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets in
  /// the line.
  const PolariscopeArrivingText.rich(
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

  /// This part's style, over [PolariscopeThemeData.arrivingTextStyle].
  ///
  /// Reads only `motion`.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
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
      painter: _Settling([
        for (var i = 0; i < 9; i++) strainColor(theme, 150 + 110.0 * i),
      ]),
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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

// Words that settle from the colours of strain to their own.
class _Settling extends RawArrivalPainter {
  const _Settling(this.strain);

  final List<Color> strain;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final t = arrival.presence.clamp(0.0, 1.0);
    final colour = strain[((1 - t) * (strain.length - 1)).round()];
    canvas.saveLayer(
      arrival.box.inflate(6),
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, Curves.easeOut.transform(t))
        ..colorFilter = ColorFilter.mode(
          colour.withValues(alpha: 1 - t * t),
          BlendMode.srcATop,
        ),
    );
    arrival.paint();
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is _Settling && listEquals(other.strain, strain);

  @override
  int get hashCode => Object.hashAll(strain);
}
