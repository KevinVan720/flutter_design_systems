import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Words that lead somewhere, in the accent: in a line of text or alone.
///
/// ```dart
/// OneLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// {@category Actions}
class OneLink extends StatelessWidget {
  /// A link that reads [child].
  const OneLink({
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

  /// Its look over [OneThemeData.linkStyle]: the levers, the words, the
  /// padding and the cursor.
  final OneStyle? style;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).linkStyle];
    return RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: OnePart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        final ink = part.ink(part.accent);
        return OnePressable(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The words line up with others; what a press lays under them
              // is a little wider.
              Positioned(
                left: -3,
                right: -3,
                top: 0,
                bottom: 0,
                child: part.surface(
                  oneLinkFace(part),
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                padding: part.padding(const EdgeInsets.symmetric(vertical: 2)),
                child: DefaultTextStyle.merge(
                  style: part.text(
                    const TextStyle(decoration: TextDecoration.none),
                    ink,
                  ),
                  child: child,
                ),
              ),
            ],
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// The face under a link's words: none, with a corner for what a press lays
/// over it. Not exported.
OneFace oneLinkFace(OnePart part) =>
    OneFace(fill: part.colors.card.withValues(alpha: 0), radius: 6);
