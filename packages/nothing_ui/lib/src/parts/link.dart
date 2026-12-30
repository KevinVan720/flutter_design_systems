import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Words that lead somewhere, underlined: in a line of text or alone.
///
/// The line is grey, and as dark as the words under a pointer.
///
/// ```dart
/// NothingLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class NothingLink extends StatelessWidget {
  /// A link that reads [child].
  const NothingLink({
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
    required this.child,
  });

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [NothingThemeData.linkStyle]: the words, the
  /// padding and the cursor.
  final NothingStyle? style;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).linkStyle];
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
      mouseCursor: NothingPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = NothingPart(context, layers, states);
        final c = part.colors;
        final over = part.isOver;
        final ink = part.ink(c.ink);
        final words = part.surface(
          nothingLinkFace(part),
          rim: false,
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(horizontal: 3, vertical: inSentence ? 0 : 2),
            ),
            child: DefaultTextStyle.merge(
              style: part
                  .text(const TextStyle(), ink)
                  .copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: over
                        ? ink
                        : ink.withValues(alpha: ink.a * 0.4),
                    decorationThickness: 1,
                  ),
              child: child,
            ),
          ),
        );
        return inSentence ? words : NothingPressable(child: words);
      },
    );
    return inSentence ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face under a link's words: nothing but the ring of focus. Not
/// exported.
NothingFace nothingLinkFace(NothingPart part) => NothingFace(
  fill: part.colors.disc.withValues(alpha: 0),
  radius: math.min(5, part.corners.control),
);
