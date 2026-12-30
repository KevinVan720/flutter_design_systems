import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'knobs.dart';
import 'parts/glyph.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// A list that stays at its end while rows are added, such as a chat or a log.
/// When the user scrolls away, it stays there and shows a button back to the
/// end.
///
/// The newest row must be the last.
///
/// ```dart
/// ComicFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class ComicFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const ComicFollowEnd({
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

  /// Its style, over [ComicComponentThemes.followEndStyle].
  ///
  /// Uses only `motion` and `padding`, which is the distance from the button to
  /// the edges.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final inset =
        (style?.padding ?? t.components.followEndStyle.padding)?.resolve(
          const {},
        ) ??
        const EdgeInsets.all(ComicSpace.near);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          t.components.followEndStyle.motion ??
          RawMotion.timed(duration: t.motion.move, curve: t.motion.standard),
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
                  motion: RawMotion.timed(
                    duration: t.motion.raise,
                    curve: Curves.linear,
                  ),
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, swap, child) => ComicLanding(
                    presence: swap.presence,
                    cutAway: swap.isLeaving,
                    curve: t.motion.enter,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? ComicIconButton(
                          const ComicGlyph(RawGlyph.expand),
                          semanticLabel: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: ComicButton(
                            size: ComicButtonSize.small,
                            icon: const ComicGlyph(RawGlyph.expand),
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}
