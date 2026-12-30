import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'scan.dart';
import 'theme.dart';

/// Keeps a list at its end while new rows are added there, as in a chat or a
/// log. When somebody scrolls away, the list stays, and a button with the
/// number of new rows goes back to the end.
///
/// In a chat, [keepInView] keeps the start of a long answer in view.
///
/// ```dart
/// CyberdeckFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class CyberdeckFollowEnd extends StatelessWidget {
  /// Follows the end of [child], which [controller] scrolls.
  const CyberdeckFollowEnd({
    super.key,
    required this.controller,
    required this.child,
    this.keepInView,
    this.alignment = Alignment.bottomCenter,
    this.newCount = 0,
    this.onFollowingChanged,
    this.semanticLabel,
    this.newLabel,
    this.style,
  });

  /// The scroll controller of [child].
  final ScrollController controller;

  /// A vertical scroll view with its newest row at the end.
  final Widget child;

  /// The key of a row that must stay in view, such as the last question of a
  /// chat. Null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is.
  final AlignmentGeometry alignment;

  /// How many rows were added since the list stopped following; 0 shows no
  /// number.
  final int newCount;

  /// Called when the list stops or starts following its end.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null takes
  /// `RawWidgetsLocalizations.followEndLabel`, in the app's language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null takes
  /// `RawWidgetsLocalizations.newCountLabel`.
  final String Function(int count)? newLabel;

  /// Its style, over [CyberdeckThemeData.followEndStyle]. Uses only `motion`
  /// and `padding`, which is the distance from the button to the edges.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final inset =
        (style?.padding ?? theme.followEndStyle?.padding)?.resolve(const {}) ??
        const EdgeInsets.all(CyberdeckSpacing.small);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ?? theme.followEndStyle?.motion ?? theme.motion.travel,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: Padding(
              padding: inset,
              child: Align(
                alignment: details.alignment,
                child: RawSwap<bool>(
                  value: details.isFollowing,
                  motion: theme.motion.travel,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, swap, child) => CyberdeckScan(
                    presence: swap.presence,
                    covered: swap.isAhead ? null : () => swap.covered,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? CyberdeckIconButton(
                          outlined: true,
                          // It stands on the list's words: a ground under its tints.
                          style: CyberdeckStyle(
                            backgroundColor: WidgetStateProperty.resolveWith(
                              (states) =>
                                  theme.iconButtonStyle?.backgroundColor
                                      ?.resolve(states) ??
                                  Color.alphaBlend(
                                    cyberdeckButtonColors(theme, states).fill,
                                    theme.colors.surface,
                                  ),
                            ),
                          ),
                          icon: cyberdeckGlyph(context, RawGlyph.expand),
                          semanticLabel: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: CyberdeckButton(
                            icon: cyberdeckGlyph(context, RawGlyph.expand),
                            onPressed: details.toEnd,
                            child: Text(
                              (newLabel ?? words.newCountLabel)(newCount),
                            ),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ScrollController>('controller', controller))
      ..add(
        DiagnosticsProperty<GlobalKey>(
          'keepInView',
          keepInView,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.bottomCenter,
        ),
      )
      ..add(IntProperty('newCount', newCount, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onFollowingChanged',
          onFollowingChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(int count)?>.has(
          'newLabel',
          newLabel,
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}
