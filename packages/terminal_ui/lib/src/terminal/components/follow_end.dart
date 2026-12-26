import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/typed.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';

/// Keeps a list at its end while rows come in there (a chat, a log, a live
/// feed), and leaves it alone once its reader looks elsewhere; a button over
/// its foot then goes back to the newest row, with the count of those that
/// came since. The list steps to each new end at once, as a
/// terminal scrolls.
///
/// The reader lets go with the wheel, a finger, a key, the scroll bar or by
/// dragging over the text with a mouse. Under Reduce Motion the list stands at
/// its new end at once.
///
/// ```dart
/// TermFollowEnd(controller: scroll, newCount: unread, child:
/// ListView(controller: scroll, children: messages))
/// ```
class TermFollowEnd extends StatelessWidget {
  /// Follows the end of [child], scrolled by [controller].
  const TermFollowEnd({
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

  /// The controller [child] scrolls on.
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

  /// This part's style, over the theme's
  /// [TermComponentThemes.followEnd].
  ///
  /// Reads only `motion`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final semanticLabel =
        this.semanticLabel ?? termSmall(context, words.followEndLabel);
    final newLabel = this.newLabel ?? words.newCountLabel;
    final theme = TermTheme.of(context);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          TermTheme.of(context).components.followEnd?.motion ??
          RawMotion.none,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: Center(
              child: RawSwap<bool>(
                value: details.isFollowing,
                motion:
                    style?.motion ??
                    TermTheme.of(context).components.followEnd?.motion ??
                    termTypingOf(context),
                sizeMotion: RawMotion.none,
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                transitionBuilder: (context, swap, child) =>
                    TermTyped(presence: swap.presence, child: child),
                builder: (context, following) => following
                    ? const SizedBox.shrink()
                    : Semantics(
                        hint: newCount == 0 ? null : semanticLabel,
                        child: ColoredBox(
                          color: theme.background,
                          child: TermButton(
                            label: Text(
                              '${theme.glyphs.down} '
                              '${newCount == 0 ? semanticLabel : newLabel(newCount)}',
                              semanticsLabel: newCount == 0
                                  ? semanticLabel
                                  : newLabel(newCount),
                            ),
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
      ..add(IntProperty('newCount', newCount, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onFollowingChanged',
          onFollowingChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}
