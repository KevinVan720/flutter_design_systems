import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A link, alone or in a sentence.
///
/// In a sentence it has the style of the text around it:
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     text: 'See ',
///     children: [
///       WidgetSpan(
///         alignment: PlaceholderAlignment.baseline,
///         baseline: TextBaseline.alphabetic,
///         child: AntLink(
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
class AntLink extends StatelessWidget {
  /// A link with [child].
  const AntLink({
    super.key,
    required this.onPressed,
    this.danger = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
    this.style,
    required this.child,
  });

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it leads to something destructive, such as deleting. It is then
  /// red.
  final bool danger;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The name for a screen reader; the text when null.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [AntThemeData.linkStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).linkStyle];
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
      excludeSemantics: semanticLabel != null,
      statesController: statesController,
      mouseCursor: AntPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = AntPart(context, layers, states);
        final c = part.colors;
        final ink = part.ink(
          part.isDisabled
              ? c.textQuaternary
              : part.toneOf(danger ? c.error : c.link),
        );
        final around = DefaultTextStyle.of(context);
        final words = part.surface(
          AntFace(fill: c.container.withValues(alpha: 0), radius: 0),
          child: Padding(
            padding: part.padding(EdgeInsets.zero),
            child: AntWords(
              style: part.text(inSentence ? around.style : part.type.base, ink),
              duration: antSlow,
              child: child,
            ),
          ),
        );
        return inSentence ? words : AntPressable(child: words);
      },
    );
    return inSentence ? MediaQuery.withNoTextScaling(child: link) : link;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('danger', value: danger, ifTrue: 'danger'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
