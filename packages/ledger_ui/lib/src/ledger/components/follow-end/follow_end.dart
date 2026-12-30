import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../style.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';

/// Keeps a list at its newest row while rows are added, as in a chat.
///
/// Once the reader scrolls away, the list stays where it is and a button leads
/// back to the end.
///
/// ```dart
/// LedgerFollowEnd(controller: scroll, child: ListView(controller: scroll, children: messages))
/// ```
class LedgerFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const LedgerFollowEnd({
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

  /// A vertical scroll view with [controller], its newest row last.
  final Widget child;

  /// The key of a row that stays in view while the list follows, such as the
  /// last question of a chat; null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is.
  final AlignmentGeometry alignment;

  /// How many rows are new since the reader scrolled away; 0 shows no number.
  final int newCount;

  /// Called with whether the list follows its end when that changes. Start
  /// counting [newCount] when it is false.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null takes one in the app's
  /// language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null takes one in the
  /// app's language.
  final String Function(int count)? newLabel;

  /// Its style, over [LedgerComponentThemes.followEnd]. `padding` is the space
  /// around the button.
  ///
  /// Uses only `padding` and `motion`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        context.ledgerTheme.components.followEnd?.motion ??
        context.ledgerTheme.motion.base;
    final inset =
        (style?.padding ?? context.ledgerTheme.components.followEnd?.padding)
            ?.resolve(const {}) ??
        const EdgeInsets.all(LedgerSpacing.s16);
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
                  transitionBuilder: (context, details, child) =>
                      FadeTransition(opacity: details.presence, child: child),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? LedgerIconButton.outlined(
                          const Icon(LucideIcons.arrowDown),
                          semanticLabel: name,
                          // The list's words don't show through it.
                          style: LedgerStyle(
                            backgroundColor: WidgetStatePropertyAll(
                              context.ledgerTheme.surface,
                            ),
                          ),
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: name,
                          child: LedgerButton(
                            Text(
                              newLabel?.call(newCount) ??
                                  words.newCountLabel(newCount),
                            ),
                            size: LedgerButtonSize.small,
                            icon: const Icon(LucideIcons.arrowDown),
                            onPressed: details.toEnd,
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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}
