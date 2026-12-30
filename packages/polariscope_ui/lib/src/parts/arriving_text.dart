import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/strain.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// A text that is still being written, such as live captions or an answer. Give
/// it the whole text so far each time; new words fade in.
///
/// Use one for every paragraph, so that a long text stays fast. A screen reader
/// isn't told about new words; announce the start and the end yourself.
///
/// ```dart
/// PolariscopeArrivingText('The first train leaves at ', done: false)
/// ```
class PolariscopeArrivingText extends StatelessWidget {
  /// The [text] so far.
  PolariscopeArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The [span] so far, with styles and links.
  const PolariscopeArrivingText.rich(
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

  /// Whether the first words fade in too, for a paragraph that follows another.
  final bool isNew;

  /// The text style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [PolariscopeThemeData.arrivingTextStyle].
  ///
  /// Uses only `motion`.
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
