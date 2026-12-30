import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'shared/flap.dart';
import 'shared/glyphs.dart';
import 'theme.dart';

/// Keeps a list at its end while new rows arrive, as in a chat or a log. When
/// the user scrolls away it stays there, and a button leads back to the newest
/// row, with the number of new ones. With Reduce Motion it moves at once.
///
/// In a chat, [keepInView] lets the user read a long answer from its beginning:
/// the list stops when the question is at the top.
///
/// ```dart
/// ApplianceFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class ApplianceFollowEnd extends StatelessWidget {
  /// Follows the end of [child], which scrolls with [controller].
  const ApplianceFollowEnd({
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

  /// The controller of [child].
  final ScrollController controller;

  /// A vertical scroll view with [controller], and its newest row last.
  final Widget child;

  /// The key of the row that must stay in view, as the last question in a chat.
  /// Null always follows the end, as for a log.
  final GlobalKey? keepInView;

  /// Where the button stands over the list. At [AlignmentDirectional.bottomEnd]
  /// it leaves the middle free.
  final AlignmentGeometry alignment;

  /// How many rows have come since the user scrolled away, which you count with
  /// [onFollowingChanged]; 0 shows no number.
  final int newCount;

  /// Called with false when the user scrolls away from the end, and with true
  /// when the list follows it again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null uses
  /// `RawWidgetsLocalizations.followEndLabel` in the user's language.
  final String? semanticLabel;

  /// The text on the button for a number of new rows; null uses
  /// `RawWidgetsLocalizations.newCountLabel` in the user's language.
  final String Function(int count)? newLabel;

  /// Its style, over [ApplianceThemeData.followEndStyle].
  ///
  /// Uses only `motion`, and `padding` for the distance of the button from the
  /// edges.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final inset =
        (style?.padding ?? theme.followEndStyle?.padding)?.resolve(const {}) ??
        const EdgeInsets.all(ApplianceSpacing.medium);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ?? theme.followEndStyle?.motion ?? theme.motion.slide,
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
                  motion: theme.motion.lid,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, swap, child) => ApplianceShown(
                    presence: swap.presence,
                    covered: swap.isAhead ? null : () => swap.covered,
                    from: 8,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? ApplianceIconButton(
                          icon: applianceExpandGlyph(context),
                          semanticLabel: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: ApplianceButton(
                            icon: applianceExpandGlyph(context),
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
