import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/static_color.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Words that lead somewhere, in the accent with a line under them.
///
/// In a sentence it takes the sentence's type:
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     text: 'See ',
///     children: [
///       WidgetSpan(
///         alignment: PlaceholderAlignment.baseline,
///         baseline: TextBaseline.alphabetic,
///         child: SpectrumLink(
///           onPressed: open,
///           child: const Text('how hours are counted'),
///         ),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Actions}
class SpectrumLink extends StatelessWidget {
  /// A link that reads [child].
  const SpectrumLink({
    super.key,
    required this.onPressed,
    this.secondary = false,
    this.quiet = false,
    this.staticColor,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
    required this.child,
  });

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it has the colour of the words round it.
  final bool secondary;

  /// Whether the line shows only under a pointer and with the keyboard's focus.
  final bool quiet;

  /// Its colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.linkStyle]: the words, the corner of the
  /// ring and the padding.
  final SpectrumStyle? style;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).linkStyle];
    // In a sentence (a WidgetSpan) it is some of its words: the sentence scales
    // it with the reader's text size, and it is no taller than the line.
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(
        layers,
        enabled: onPressed != null,
        isLink: true,
      ),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states);
        final c = part.colors;
        final own = staticColor;
        final ink = part.ink(
          own != null
              ? own[1000]
              : part.isDisabled
              ? c.disabled
              : secondary
              ? part.inkOwn
              : part.step(c.accent, 900),
        );
        final lined = !quiet || part.isHovered || part.isFocused;
        final type = inSentence
            ? const TextStyle()
            : spectrumWeight(part.words, 500);
        final words = part.surface(
          SpectrumFace(
            fill: c.base.withValues(alpha: 0),
            radius: part.corners.box,
          ),
          sinks: false,
          child: Padding(
            padding: part.padding(EdgeInsets.zero),
            child: DefaultTextStyle.merge(
              style: part
                  .text(type, ink)
                  .copyWith(
                    decoration: lined
                        ? TextDecoration.underline
                        : TextDecoration.none,
                    decorationColor: ink,
                  ),
              child: child,
            ),
          ),
        );
        return SpectrumRing.of(
          own,
          inSentence ? words : SpectrumPressable(child: words),
        );
      },
    );
    return inSentence ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('secondary', value: secondary, ifTrue: 'secondary'))
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
