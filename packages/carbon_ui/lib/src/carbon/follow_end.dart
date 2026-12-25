import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/change.dart';
import 'theme.dart';

/// A list that stays at its newest row while rows come in: a chat, a log, a
/// live feed. Once its reader scrolls away or selects text it stays where it
/// is, and a square button at its foot leads back, with a count of what is new.
///
/// It wraps a scroll view on [controller] whose newest row is its last. A
/// screen reader hears the button's name and the count. Under Reduce Motion
/// the list is at its new end at once.
///
/// ```dart
/// CarbonFollowEnd(controller: scroll, child: ListView(controller: scroll, children: messages))
/// ```
///
/// {@category Lists and data}
class CarbonFollowEnd extends StatelessWidget {
  /// Keeps [child], scrolled by [controller], at its end.
  const CarbonFollowEnd({
    super.key,
    required this.controller,
    required this.child,
    this.keepInView,
    this.newCount = 0,
    this.onFollowingChanged,
    this.semanticLabel,
    this.newLabel,
    this.style,
  });

  /// The scroll view's own controller.
  final ScrollController controller;

  /// Any vertical scroll view on [controller], its newest row last.
  final Widget child;

  /// The key of the row that following doesn't push out of the view, the last
  /// question of a chat: a long answer is then read from its start. The next
  /// question's key follows anew. Null: the list always follows its end, as a
  /// log or a feed does.
  final GlobalKey? keepInView;

  /// How many rows came since the reader let go of the end
  /// ([onFollowingChanged]); 0 shows no count.
  final int newCount;

  /// Told when the list lets go of its end, and when it follows again.
  final ValueChanged<bool>? onFollowingChanged;

  /// What a screen reader calls the button; null:
  /// `RawWidgetsLocalizations.followEndLabel`, in the reader's language.
  final String? semanticLabel;

  /// The words on the button for a count of new rows; null:
  /// `RawWidgetsLocalizations.newCountLabel`.
  final String Function(int count)? newLabel;

  /// This part's style, over [CarbonThemeData.followEndStyle].
  ///
  /// Reads only `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        context.carbonTheme.followEndStyle?.motion ??
        context.carbonTheme.motion.panel;
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      onFollowingChanged: onFollowingChanged,
      motion: motion,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          PositionedDirectional(
            start: CarbonSpacing.spacing05,
            end: CarbonSpacing.spacing05,
            bottom: CarbonSpacing.spacing05,
            child: Center(
              child: RawSwap<bool>(
                value: details.isFollowing,
                motion: motion,
                sizeMotion: RawMotion.none,
                alignment: Alignment.bottomCenter,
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
