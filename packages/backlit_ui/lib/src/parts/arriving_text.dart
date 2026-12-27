import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lit_ink.dart';

/// Text that is still being written: live captions, dictation, a translation
/// while someone speaks. Give it all the text so far, again and again. New
/// words come in the colours of the light, which run on along the line, and
/// turn to ink as they settle; what has arrived never moves. The last word
/// waits until it is whole. Under Reduce Motion new words stand there at once.
///
/// It is set as a [Text] is, one paragraph to each: a long text is a list of
/// them, and only the last one costs anything as it grows. A screen reader
/// reads what has arrived; say once that it began and once that it ended.
///
/// ```dart
/// BacklitArrivingText('The first train leaves at ', done: false)
/// ```
///
/// {@category Display}
class BacklitArrivingText extends StatelessWidget {
  /// [text], all of it so far.
  BacklitArrivingText(
    String text, {
    super.key,
    required this.done,
    this.isNew = false,
    this.textStyle,
    this.style,
  }) : span = TextSpan(text: text);

  /// [span], all of it so far: words in several styles, links, small widgets
  /// in the line.
  const BacklitArrivingText.rich(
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

  /// Whether the words it starts with come in as well: the next paragraph of
  /// a text that is still being written.
  final bool isNew;

  /// The text's own style, over the [DefaultTextStyle].
  final TextStyle? textStyle;

  /// Its look over [BacklitThemeData.arrivingTextStyle]: how the words come
  /// ([RawStyle.motion]) and the light in them ([RawStyle.slots]).
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).arrivingTextStyle,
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
        part.isPlain ? null : backlitLitInks(part),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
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
          ..shader = backlitInkShader(inks, 0, _length),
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
