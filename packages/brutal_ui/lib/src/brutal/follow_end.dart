import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'shared/glyph_slot.dart';
import 'theme.dart';

/// Keeps a list at its end while rows are added there, as in a chat or a log.
///
/// When the user scrolls away it stops, and a button goes back to the newest
/// row, with the number of new ones. In a chat, [keepInView] stops the list
/// when the last question has reached the top, so that a long answer can be
/// read from its start.
///
/// ```dart
/// BrutalFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class BrutalFollowEnd extends StatelessWidget {
  /// Follows the end of [child].
  const BrutalFollowEnd({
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

  /// A vertical scroll view with this [controller], with its newest row last.
  final Widget child;

  /// The key of a row that must stay in view, such as the last question of a
  /// chat. A new key starts again. Null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is over the list. [AlignmentDirectional.bottomEnd] leaves
  /// the middle free for rows with buttons of their own.
  final AlignmentGeometry alignment;

  /// The number of new rows since the user scrolled away; 0 shows none.
  final int newCount;

  /// Called when the list stops following its end and when it starts again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null uses that of ui_core in
  /// the user's language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null uses that of
  /// ui_core in the user's language.
  final String Function(int count)? newLabel;

  /// Its style, over [BrutalThemeData.followEndStyle].
  ///
  /// Uses only `motion` and `padding`, which is the distance of the button from
  /// the edges.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final shift = theme.shadowIn(Directionality.of(context));
    final inset =
        (style?.padding ?? theme.followEndStyle?.padding)?.resolve(const {}) ??
        const EdgeInsets.all(BrutalSpacing.regular);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ?? theme.followEndStyle?.motion ?? theme.motion.overlay,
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
                  motion: theme.motion.press,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  // There in one step, then off its shadow as a press lets go.
                  transitionBuilder: (context, swap, child) => AnimatedBuilder(
                    animation: swap.presence,
                    child: child,
                    builder: (context, child) => Transform.translate(
                      offset: shift * (1 - swap.presence.value),
                      child: child,
                    ),
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? BrutalIconButton(
                          icon: brutalGlyph(context, RawGlyph.expand),
                          tooltip: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: BrutalButton(
                            icon: brutalGlyph(context, RawGlyph.expand),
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
