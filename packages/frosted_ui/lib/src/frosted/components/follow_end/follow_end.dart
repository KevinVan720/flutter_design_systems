import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../glyphs.dart';
import '../../parts/glide.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/round_button.dart';

/// Keeps a list at its end while new rows come, as in a chat or a log. When the
/// reader scrolls away it stays where it is, and a button with the number of
/// new rows goes back to the end.
///
/// In a chat [keepInView] stops at the last question, so that a long answer can
/// be read from its beginning. Under Reduce Motion the list moves at once.
///
/// ```dart
/// FrostedFollowEnd(controller: scroll, newCount: unread, child:
/// ListView(controller: scroll, children: messages))
/// ```
class FrostedFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end, with its [controller].
  const FrostedFollowEnd({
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

  /// The controller of the list.
  final ScrollController controller;

  /// The list that scrolls, with its newest row last.
  final Widget child;

  /// The key of a row that stays visible, as the last question of a chat. The
  /// key of another row starts anew. With null the list always goes to its end.
  final GlobalKey? keepInView;

  /// Where the button is over the list. At [AlignmentDirectional.bottomEnd] it
  /// doesn't cover buttons in the middle of the rows.
  final AlignmentGeometry alignment;

  /// How many rows came since the reader scrolled away ([onFollowingChanged]);
  /// 0 shows no number.
  final int newCount;

  /// Called when the list stops following its end, and when it follows again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null uses
  /// `RawWidgetsLocalizations.followEndLabel`.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null uses
  /// `RawWidgetsLocalizations.newCountLabel`.
  final String Function(int count)? newLabel;

  /// Its style, over [FrostedComponentThemes.followEnd].
  ///
  /// Uses only `motion` and `padding`, which is the distance of its button from
  /// the edges.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final semanticLabel = this.semanticLabel ?? words.followEndLabel;
    final newLabel = this.newLabel ?? words.newCountLabel;
    final timing = context.frostedTheme.motion;
    final glide = RawMotion.timed(duration: timing.slow, curve: timing.curve);
    final inset =
        (style?.padding ?? context.frostedTheme.components.followEnd.padding)
            ?.resolve(const {}) ??
        const EdgeInsets.all(FrostedSpacing.s12);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          context.frostedTheme.components.followEnd.motion ??
          glide,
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
                  motion:
                      style?.motion ??
                      context.frostedTheme.components.followEnd.motion ??
                      glide,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, swap, child) => FrostedGlide(
                    presence: swap.presence,
                    rise: FrostedSpacing.s16,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? FrostedIconButton(
                          const Icon(FrostedGlyphs.arrowDown),
                          semanticLabel: semanticLabel,
                          onPressed: details.toEnd,
                        )
                      : FrostedButton.glass(
                          icon: const Icon(FrostedGlyphs.arrowDown),
                          semanticLabel:
                              '${newLabel(newCount)}, $semanticLabel',
                          onPressed: details.toEnd,
                          child: Text(newLabel(newCount)),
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
      ..add(
        ObjectFlagProperty<String Function(int count)?>.has(
          'newLabel',
          newLabel,
        ),
      )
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
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
