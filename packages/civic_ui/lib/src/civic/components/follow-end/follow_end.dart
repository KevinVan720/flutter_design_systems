import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/change.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';

/// A list that stays at its end while rows are added, such as a chat or a log.
/// When the user scrolls away, it stays there and shows a button back to the
/// end.
///
/// The newest row must be the last.
///
/// ```dart
/// CivicFollowEnd(controller: scroll, child: ListView(controller: scroll, children: messages))
/// ```
class CivicFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const CivicFollowEnd({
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

  /// A vertical scroll view with [controller].
  final Widget child;

  /// The key of a row that must stay visible while rows are added, such as the
  /// last question in a chat. When null, the list always goes to its end.
  final GlobalKey? keepInView;

  /// Where the button is over the list.
  final AlignmentGeometry alignment;

  /// How many rows are new since the user scrolled away, shown on the button; 0
  /// shows none. Count them from [onFollowingChanged].
  final int newCount;

  /// Called with whether the list stays at its end, when that changes.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; "Go to the newest" in the
  /// app's language when null.
  final String? semanticLabel;

  /// The label of the button with new rows, such as "3 new"; in the app's
  /// language when null.
  final String Function(int count)? newLabel;

  /// Its style, over [CivicThemeData.followEndStyle].
  ///
  /// Uses only `motion` and `padding`, the space around the button.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        context.civicTheme.followEndStyle?.motion ??
        context.civicTheme.motion.panel;
    final inset =
        (style?.padding ?? context.civicTheme.followEndStyle?.padding)?.resolve(
          const {},
        ) ??
        const EdgeInsets.all(CivicSpacing.s16);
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
                      civicFadeThrough(details.presence, child),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? CivicIconButton(
                          icon: const Icon(LucideIcons.arrowDown),
                          semanticLabel: name,
                          style: _secondary(context.civicTheme),
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: name,
                          child: CivicButton.secondary(
                            expand: false,
                            icon: const Icon(LucideIcons.arrowDown),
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

// It stands over the list's words, on the face of a secondary button.
CivicStyle _secondary(CivicThemeData t) => CivicStyle(
  backgroundColor: WidgetStatePropertyAll(t.secondaryFill),
  foregroundColor: WidgetStatePropertyAll(t.onSecondary),
  sideColor: WidgetStatePropertyAll(t.secondaryEdge),
  depth: WidgetStatePropertyAll(t.edge.depth),
);
