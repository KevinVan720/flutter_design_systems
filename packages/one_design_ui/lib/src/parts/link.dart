import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Words that lead somewhere: alone in the accent, or in a line of text, bold
/// and underlined in the text's own colour.
///
/// ```dart
/// OneLink(onPressed: openTerms, child: const Text('Terms'))
/// ```
///
/// In a text it stands in a [WidgetSpan], on the line's baseline, and leaves
/// the line as high as it is:
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     children: [
///       const TextSpan(text: 'Read the '),
///       WidgetSpan(
///         alignment: PlaceholderAlignment.baseline,
///         baseline: TextBaseline.alphabetic,
///         child: OneLink(onPressed: openTerms, child: const Text('terms')),
///       ),
///     ],
///   ),
/// )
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

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [OneThemeData.linkStyle]: the feel, the words, the
  /// padding and the cursor.
  final OneStyle? style;

  /// The words.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).linkStyle];
    // What holds a link never becomes a text, or stops being one, around it.
    final line = context.findAncestorWidgetOfExactType<RichText>();
    final inText = line != null;
    final link = RawButton(
      role: RawButtonRole.link,
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: OnePart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = OnePart(context, layers, states);
        final around = line?.text.style ?? DefaultTextStyle.of(context).style;
        final ink = part.ink(
          inText ? around.color ?? part.colors.ink : part.accentInk,
        );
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
                  rim: false,
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                padding: part.padding(
                  EdgeInsets.symmetric(vertical: inText ? 0 : 2),
                ),
                child: DefaultTextStyle(
                  style: part.text(
                    oneWeight(around, inText ? 700 : 600).copyWith(
                      decoration: inText
                          ? TextDecoration.underline
                          : TextDecoration.none,
                      decorationColor: ink,
                    ),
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
    if (!inText) return link;
    // The text makes what stands in it larger along with its words. A target
    // higher than the line would push the lines apart.
    return MediaQuery.withNoTextScaling(
      child: RawTapTargetScope(
        targets: const RawTapTargets(touch: Size.zero, pointer: Size.zero),
        child: link,
      ),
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
