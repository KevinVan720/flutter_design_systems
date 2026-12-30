import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'projected.dart';

/// Keeps a list at its end while new rows come in, as in a chat or a log.
///
/// When the user scrolls away it stops, and a button at the bottom goes back to
/// the newest row, with the number of new ones. With Reduce Motion the list
/// jumps to the end.
///
/// In a chat, [keepInView] stops the list when the question is at the top, so
/// that a long answer can be read from its start.
///
/// ```dart
/// HologramFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class HologramFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end, which scrolls with [controller].
  const HologramFollowEnd({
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

  /// The controller of the scroll view in [child].
  final ScrollController controller;

  /// A scroll view with its newest row last.
  final Widget child;

  /// The key of a row that shouldn't scroll out of view, such as the last
  /// question in a chat. A new key follows the end again. Null always follows
  /// the end.
  final GlobalKey? keepInView;

  /// Where the button is over the list.
  final AlignmentGeometry alignment;

  /// The number of rows that came in since the user scrolled away; 0 shows
  /// none.
  final int newCount;

  /// Called with false when the user scrolls away from the end, and with true
  /// when the list follows it again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null uses the text of ui_core
  /// in the user's language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null uses the text of
  /// ui_core in the user's language.
  final String Function(int count)? newLabel;

  /// Its style, over [HologramThemeData.followEndStyle].
  ///
  /// Uses only `motion` and `padding`, the distance of the button from the
  /// edges.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        theme.followEndStyle?.motion ??
        theme.motion.materialize;
    final inset =
        (style?.padding ?? theme.followEndStyle?.padding)?.resolve(const {}) ??
        const EdgeInsets.all(12);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion: motion,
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
                  motion: motion,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, details, child) => Projected(
                    presence: details.presence,
                    comes: !details.isLeaving,
                    pitch: theme.effects.raster == 0 ? 0 : theme.effects.pitch,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : RaisedKeys(
                          child: newCount == 0
                              ? HologramIconButton(
                                  icon: const Icon(LucideIcons.arrowDown),
                                  semanticLabel: way,
                                  outlined: true,
                                  onPressed: details.toEnd,
                                )
                              : Semantics(
                                  hint: way,
                                  child: HologramButton(
                                    icon: const Icon(LucideIcons.arrowDown),
                                    onPressed: details.toEnd,
                                    child: Text(
                                      (newLabel ?? words.newCountLabel)(
                                        newCount,
                                      ),
                                    ),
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
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}
