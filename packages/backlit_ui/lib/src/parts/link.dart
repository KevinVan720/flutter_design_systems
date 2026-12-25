import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Words that lead somewhere, underlined: in a line of text or alone.
///
/// Under a pointer light runs along the line. Without light the line takes the
/// words' own colour.
///
/// ```dart
/// BacklitLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class BacklitLink extends StatelessWidget {
  /// A link that reads [child].
  const BacklitLink({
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

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Whether it takes the focus when the page opens.
  final bool autofocus;

  /// What a screen reader says in place of the words.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [BacklitThemeData.linkStyle]: the light, the words, the
  /// padding and the cursor.
  final BacklitStyle? style;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).linkStyle];
    return RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: BacklitPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = BacklitPart(context, layers, states);
        final c = part.colors;
        final over = part.isOver;
        final ink = part.ink(c.ink);
        return BacklitPressable(
          child: part.surface(
            backlitLinkFace(part),
            child: Padding(
              padding: part.padding(
                const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              ),
              child: DefaultTextStyle.merge(
                style: part
                    .text(const TextStyle(), ink)
                    .copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: over ? ink : c.inkFaint,
                      decorationThickness: part.isPressed ? 2 : 1,
                    ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face under a link's words: nothing but a line of light at their foot
/// while a pointer is on them. Not exported.
BacklitFace backlitLinkFace(BacklitPart part) => BacklitFace(
  fill: part.colors.raised.withValues(alpha: 0),
  radius: 7,
  touch: 0,
);
