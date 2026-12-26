import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'knobs.dart';
import 'parts/glyph.dart';
import 'parts/landing.dart';
import 'theme.dart';

/// Keeps a list at its end while rows come in there (a chat, a log, a live
/// feed), and leaves it alone once its reader looks elsewhere; a small button
/// is then stamped over its foot, with the count of the rows that came since,
/// and goes back to the newest. The reader lets go with the wheel, a finger, a
/// key, the scroll bar or by dragging over the text with a mouse. Under Reduce
/// Motion the list stands at its new end at once.
///
/// In a chat, [keepInView] lets a long answer be read from its start: the list
/// stands still once the question is at the top.
///
/// ```dart
/// ComicFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class ComicFollowEnd extends StatelessWidget {
  /// Follows the end of [child], scrolled by [controller].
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

  /// The controller [child] scrolls on.
  final ScrollController controller;

  /// Any vertical scroll view on [controller], its newest row last.
  final Widget child;

  /// The key of the row that following doesn't push out of the view, the last
  /// question of a chat; the next question's key follows anew. Null: the list
  /// always follows its end, as a log or a feed does.
  final GlobalKey? keepInView;

  /// Where the button stands over the list, as far from every edge. At
  /// [AlignmentDirectional.bottomEnd] it leaves the middle free, for rows with
  /// buttons of their own.
  final AlignmentGeometry alignment;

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

  /// This part's style, over [ComicComponentThemes.followEndStyle].
  ///
  /// Reads only `motion` and `padding`: the button's distance to the edges, for
  /// a page whose column stands further in than this part's own.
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
