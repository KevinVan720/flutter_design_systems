import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/change.dart';
import 'theme.dart';

/// Keeps a list at its newest row while more come in, as in a chat or a log.
/// When the reader scrolls away it stays there, and a button leads back to the
/// end.
///
/// [child] is a scroll view with the same [controller] and its newest row last.
///
/// ```dart
/// CarbonFollowEnd(controller: scroll, child: ListView(controller: scroll, children: messages))
/// ```
///
/// {@category Lists and data}
class CarbonFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const CarbonFollowEnd({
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

  /// Its style, over [CarbonThemeData.followEndStyle]. `padding` is the space
  /// between the button and the edges.
  ///
  /// Uses only `padding` and `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        context.carbonTheme.followEndStyle?.motion ??
        context.carbonTheme.motion.panel;
    final inset =
        (style?.padding ?? context.carbonTheme.followEndStyle?.padding)
            ?.resolve(const {}) ??
        const EdgeInsets.all(CarbonSpacing.spacing05);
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
                      carbonFadeThrough(details.presence, child),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? CarbonIconButton(
                          icon: const Icon(CarbonIcons.arrowDown),
                          semanticLabel: name,
                          style: _filled(context.carbonTheme.colors),
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: name,
                          child: CarbonButton(
                            small: true,
                            icon: const Icon(CarbonIcons.arrowDown),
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}

// Over a list it stands on the secondary button's colours, not on none.
CarbonStyle _filled(CarbonColors c) => CarbonStyle(
  backgroundColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.pressed)
        ? c.buttonSecondaryActive
        : states.contains(WidgetState.hovered)
        ? c.buttonSecondaryHover
        : c.buttonSecondary,
  ),
  foregroundColor: WidgetStatePropertyAll(c.iconOnColor),
);
