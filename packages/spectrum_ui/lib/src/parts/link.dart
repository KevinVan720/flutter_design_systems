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

/// A text that opens another page or a website. In a sentence it has the size
/// of the text around it:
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
  /// A link with [child].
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

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it has the colour of the text around it instead of the accent
  /// colour.
  final bool secondary;

  /// Whether it is underlined only while it is hovered or focused.
  final bool quiet;

  /// White or black, for a link on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the text when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.linkStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final SpectrumStyle? style;

  /// The text.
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
