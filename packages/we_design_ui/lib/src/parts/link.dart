import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A text that opens another page or a website. In a sentence it has the size
/// of the text around it:
///
/// ```dart
/// WeLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class WeLink extends StatelessWidget {
  /// A link with [child].
  const WeLink({
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
    required this.child,
  });

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the text when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.linkStyle].
  ///
  /// Doesn't use `side`, `shadows`, `iconColor`, `iconSize` and `minimumSize`.
  final WeStyle? style;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).linkStyle];
    // In a sentence (a WidgetSpan) it is some of its words: the sentence
    // scales it with the reader's text size, and it is no taller than the line.
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final link = RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: WePart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = WePart(context, layers, states);
        final c = part.colors;
        final own = part.ink(c.link);
        final ink = part.isPressed ? own.withValues(alpha: own.a / 2) : own;
        final words = part.surface(
          weLinkFace(part),
          rim: false,
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(
                horizontal: inSentence ? 0 : 2,
                vertical: inSentence ? 0 : 2,
              ),
            ),
            child: DefaultTextStyle.merge(
              style: part
                  .text(const TextStyle(), ink)
                  .copyWith(
                    decoration: part.isHovered
                        ? TextDecoration.underline
                        : null,
                    decorationColor: ink,
                    decorationThickness: 1,
                  ),
              child: child,
            ),
          ),
        );
        return inSentence ? words : WePressable(child: words);
      },
    );
    return inSentence ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// How a link looks: only its focus ring.
WeFace weLinkFace(WePart part) => WeFace(radius: part.corners.tag);
