import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A link, in a text or alone.
///
/// ```dart
/// HyperLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class HyperLink extends StatelessWidget {
  /// A link with the text [child].
  const HyperLink({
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

  /// The name for a screen reader; null reads the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [HyperThemeData.linkStyle]: the text, the space around it
  /// and the mouse cursor.
  final HyperStyle? style;

  /// The text.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).linkStyle];
    return RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = HyperPart(context, layers, states);
        final ink = part.ink(part.accent);
        return HyperPressable(
          child: part.surface(
            hyperLinkFace(part),
            rim: false,
            child: Padding(
              padding: part.padding(
                const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              ),
              child: DefaultTextStyle.merge(
                style: part.text(
                  const TextStyle(decoration: TextDecoration.none),
                  ink,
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The surface below the text of a link, which shows only when it is pressed or
/// focused.
HyperFace hyperLinkFace(HyperPart part) =>
    HyperFace(fill: part.colors.card.withValues(alpha: 0), radius: 6);
