import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/drawn.dart';
import 'theme.dart';

/// Keeps a list at its end while new rows come in, as in a chat or a log. When the user scrolls away it stops, and a
/// button goes back to the end and tells how many rows are new.
///
/// In a chat, set [keepInView] so that a long answer can be read from its start.
///
/// ```dart
/// SketchFollowEnd(controller: scroll, newCount: unread, child: ListView(controller: scroll, children: messages))
/// ```
///
/// {@category Lists and data}
class SketchFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end, which scrolls with [controller].
  const SketchFollowEnd({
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

  /// The list, with the newest row last.
  final Widget child;

  /// The key of a row that stays in view, such as the last question of a chat: the list stops when that row is at the
  /// top. Null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is over the list. With [AlignmentDirectional.bottomEnd] it leaves the middle free.
  final AlignmentGeometry alignment;

  /// How many rows came since the user scrolled away; 0 shows no number.
  final int newCount;

  /// Called with false when the user scrolls away from the end, and with true when the list follows it again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null uses a text in the user's language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null uses a text in the user's language.
  final String Function(int count)? newLabel;

  /// The style; it overrides [SketchThemeData.followEndStyle]. Uses only `motion` and `padding`, which is the distance
  /// of the button from the edges.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final theme = SketchTheme.of(context);
    final motion =
        style?.motion ?? theme.followEndStyle?.motion ?? theme.motion.panel;
    final semanticLabel = this.semanticLabel ?? words.followEndLabel;
    // It stands over the list's words: a plain key's paper and line.
    final ground = RawStyle.from(
      backgroundColor: theme.colors.surface,
      sideColor: theme.colors.pencil,
    );
    final inset =
        (style?.padding ?? theme.followEndStyle?.padding)?.resolve(const {}) ??
        const EdgeInsets.all(SketchSpacing.medium);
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
                  transitionBuilder: (context, swap, child) =>
                      SketchDrawn(presence: swap.presence, child: child),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? SketchIconButton(
                          icon: const Icon(SketchIcons.arrowDown),
                          semanticLabel: semanticLabel,
                          style: theme.iconButtonStyle?.merge(ground) ?? ground,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: semanticLabel,
                          child: SketchButton(
                            icon: const Icon(SketchIcons.arrowDown),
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}
