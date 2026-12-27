import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'tone.dart';

/// A coloured dot before a word: how something stands, where a [SpectrumBadge]
/// would be too loud.
///
/// ```dart
/// const SpectrumStatusLight(
///   tone: SpectrumTone.positive,
///   child: Text('On time'),
/// )
/// ```
///
/// {@category Feedback}
class SpectrumStatusLight extends StatelessWidget {
  /// A dot beside [child].
  const SpectrumStatusLight({
    super.key,
    required this.child,
    this.tone = SpectrumTone.neutral,
    this.hue,
    this.size = SpectrumSize.m,
    this.style,
  });

  /// The word.
  final Widget child;

  /// What the dot says; a neutral one has grey words.
  final SpectrumTone tone;

  /// A colour that says nothing but which kind it is, in place of [tone].
  final SpectrumHue? hue;

  /// How large it is.
  final SpectrumSize size;

  /// Its look over [SpectrumThemeData.statusLightStyle]: the words, and the dot
  /// as [SpectrumStyle.iconColor].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      [style, SpectrumTheme.of(context).statusLightStyle],
      const {},
      size: size,
    );
    final c = part.colors;
    final own = hue;
    final grey = own == null && tone == SpectrumTone.neutral;
    final words = part.text(part.words, part.ink(grey ? c.detail : c.body));
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(part.line),
          child: Center(
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: part.iconInk(own == null ? tone.mark(c) : c.markOf(own)),
              ),
              child: SizedBox.square(
                dimension: part.px(switch (size) {
                  SpectrumSize.xs || SpectrumSize.s => 8,
                  SpectrumSize.m => 10,
                  SpectrumSize.l => 12,
                  SpectrumSize.xl => 14,
                }),
              ),
            ),
          ),
        ),
        SizedBox(width: part.gap),
        Flexible(
          child: DefaultTextStyle(style: words, child: child),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<SpectrumTone>('tone', tone, defaultValue: null))
      ..add(EnumProperty<SpectrumHue>('hue', hue, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
