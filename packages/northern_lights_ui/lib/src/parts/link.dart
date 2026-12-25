import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Words that lead somewhere, underlined: in a line of text or alone.
///
/// Under a pointer the line lights up. Without light it takes the words' own
/// colour.
///
/// ```dart
/// AuroraLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class AuroraLink extends StatelessWidget {
  /// A link that reads [child].
  const AuroraLink({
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

  /// Its look over [AuroraThemeData.linkStyle]: the light, the words, the
  /// padding and the cursor.
  final AuroraStyle? style;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).linkStyle];
    return RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: AuroraPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final over = part.isOver;
        final ink = part.ink(c.ink);
        return AuroraPressable(
          child: part.surface(
            auroraLinkFace(part),
            child: Padding(
              padding: part.padding(
                const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              ),
              child: DefaultTextStyle.merge(
                style: part
                    .text(const TextStyle(), ink)
                    .copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: over && part.isPlain
                          ? ink
                          : c.inkFaint.withValues(alpha: over ? 0 : 0.8),
                      decorationThickness: 1,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The face under a link's words: nothing but a line of light at their foot
/// while a pointer is on them. Not exported.
AuroraFace auroraLinkFace(AuroraPart part) => AuroraFace(
  fill: part.colors.raised.withValues(alpha: 0),
  hairline: 0,
  radius: 5,
  reach: 0,
  flare: part.isOver && !part.isPlain
      ? const AuroraFlare(width: 1, height: 9, followsPointer: true)
      : null,
);
