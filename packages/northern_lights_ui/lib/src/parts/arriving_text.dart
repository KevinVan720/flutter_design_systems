import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lit_ink.dart';

/// A text that is still being written, such as an answer of an assistant or
/// live captions. Give it the whole text each time.
///
/// New words appear in colour, and the last one waits until it is whole. Use
/// one for each paragraph of a long text. A screen reader reads all that has
/// arrived; tell it yourself when the text starts and ends.
///
/// ```dart
/// AuroraArrivingText('The first train leaves at ', done: false)
/// ```
///
/// {@category Display}
class AuroraArrivingText extends StatelessWidget {
  /// The text [text] so far.
  AuroraArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// The text [span] so far, with styles, links or widgets in it.
  const AuroraArrivingText.rich(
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

  /// Whether the text it starts with appears word by word too, as for the next
  /// paragraph of the same text.
  final bool isNew;

  /// The style of the text, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its style, over [AuroraThemeData.arrivingTextStyle]: how words appear
  /// ([RawStyle.motion]) and their colours ([RawStyle.slots]).
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).arrivingTextStyle,
    ], const {});
    return RawArrivingText(
      span,
      done: done,
      isNew: isNew,
      style: textStyle,
      motion:
          part.look.motion ??
          const RawMotion.timed(duration: Duration(milliseconds: 620)),
      painter: _Lit(
        part.isPlain ? null : auroraLitInks(part),
        part.effects.light!.clamp(0.0, 1.0),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// Words that clear in the light, which goes out of them as they settle.
@immutable
class _Lit extends RawArrivalPainter {
  const _Lit(this.inks, this.light);

  // The colours of the light; null without light.
  final List<Color>? inks;

  final double light;

  static const Curve _clearing = Interval(0, 0.35, curve: Curves.easeOut);
  static const Curve _settling = Interval(0.25, 1, curve: Curves.easeInOut);

  // How far the colours run along the line before they turn back.
  static const double _length = 340;

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) {
    final there = arrival.presence.clamp(0.0, 1.0);
    final box = arrival.box.inflate(2);
    canvas.saveLayer(
      box,
      Paint()..color = Color.fromRGBO(0, 0, 0, _clearing.transform(there)),
    );
    arrival.paint();
    final left = light * (1 - _settling.transform(there));
    if (inks case final inks? when left > 0) {
      canvas.drawRect(
        box,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..color = Color.fromRGBO(0, 0, 0, left)
          ..shader = auroraInkShader(inks, 0, _length),
      );
    }
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is _Lit && other.light == light && listEquals(other.inks, inks);

  @override
  int get hashCode => Object.hash(light, Object.hashAll(inks ?? const []));
}
