import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/palette.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'tone.dart';

/// A coloured dot with a text, for a status.
///
/// For one that must be noticed, use a [SpectrumBadge].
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
  /// A dot with [child].
  const SpectrumStatusLight({
    super.key,
    required this.child,
    this.tone = SpectrumTone.neutral,
    this.hue,
    this.size = SpectrumSize.m,
    this.style,
  });

  /// The text.
  final Widget child;

  /// The status, which sets the colour of the dot.
  final SpectrumTone tone;

  /// A colour for a category, instead of [tone].
  final SpectrumHue? hue;

  /// The size.
  final SpectrumSize size;

  /// Its style, over [SpectrumThemeData.statusLightStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle` and `iconColor`, the colour of
  /// the dot.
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
