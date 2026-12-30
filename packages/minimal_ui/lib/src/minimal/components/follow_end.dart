import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/timed.dart';
import '../theme.dart';
import 'button.dart';
import 'icon_button.dart';

/// Keeps a list at its newest row while more come in, as in a chat or a log.
/// When the reader scrolls away it stays there, and a button leads back to the
/// end.
///
/// [child] is a scroll view with the same [controller] and its newest row last.
///
/// ```dart
/// MinimalFollowEnd(controller: scroll, child: ListView(controller: scroll, children: messages))
/// ```
class MinimalFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const MinimalFollowEnd({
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

  /// The scroll view, with its newest row last.
  final Widget child;

  /// The key of a row that stays in view, such as the last question in a chat,
  /// so that a long answer is read from its start. Null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button stands.
  final AlignmentGeometry alignment;

  /// How many rows are new since the reader scrolled away, for the button to
  /// show. Count them with [onFollowingChanged].
  final int newCount;

  /// Called with false when the list stops following its end, and with true
  /// when it follows it again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader;
  /// `RawWidgetsLocalizations.followEndLabel` when null.
  final String? semanticLabel;

  /// Makes the label of the button from [newCount];
  /// `RawWidgetsLocalizations.newCountLabel` when null.
  final String Function(int count)? newLabel;

  /// Its style, over [MinimalComponentThemes.followEnd]. `padding` is the space
  /// between the button and the edges.
  ///
  /// Uses only `motion` and `padding`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        context.minimalTheme.components.followEnd?.motion ??
        minimalTimed(context.minimalTheme, context.minimalTheme.motion.slow);
    final inset =
        (style?.padding ?? context.minimalTheme.components.followEnd?.padding)
            ?.resolve(const {}) ??
        const EdgeInsets.all(MinimalSpacing.s12);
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
                      minimalFadeThrough(details.presence, child),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? MinimalIconButton(
                          const Icon(LucideIcons.arrowDown),
                          semanticLabel: name,
                          size: MinimalButtonSize.small,
                          variant: MinimalIconButtonVariant.outline,
                          style: _lifted(context),
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: name,
                          child: MinimalButton(
                            size: MinimalButtonSize.small,
                            variant: MinimalButtonVariant.secondary,
                            icon: const Icon(LucideIcons.arrowDown),
                            style: _lifted(context),
                            onPressed: details.toEnd,
                            child: Text(
                              newLabel?.call(newCount) ??
                                  words.newCountLabel(newCount),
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
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// What floats over the page casts the menus' shadow and hides what is under
// it.
MinimalStyle _lifted(BuildContext context) => MinimalStyle(
  backgroundColor: WidgetStatePropertyAll(context.minimalTheme.card),
  shadows: WidgetStatePropertyAll(context.minimalTheme.elevation.md),
);
