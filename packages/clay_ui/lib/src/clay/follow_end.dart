import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'localizations.dart';
import 'shared/glyph_slot.dart';
import 'shared/settle.dart';
import 'theme.dart';

/// Keeps a list at its end while rows come in there (a chat, a log, a live
/// feed), and leaves it alone once its reader looks elsewhere; a button over
/// its foot then goes back to the newest row, with the count of those that
/// came since. The list gives way to each new row and settles.
///
/// The reader lets go with the wheel, a finger, a key, the scroll bar or by
/// dragging over the text with a mouse. Under Reduce Motion the list stands at
/// its new end at once.
///
/// ```dart
/// ClayFollowEnd(controller: scroll, newCount: unread, child:
/// ListView(controller: scroll, children: messages))
/// ```
class ClayFollowEnd extends StatelessWidget {
  /// Follows the end of [child], scrolled by [controller].
  const ClayFollowEnd({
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
  /// question of a chat: a long answer is then read from its start. The next
  /// question's key follows anew. Null: the list always follows its end, as a
  /// log or a feed does.
  final GlobalKey? keepInView;

  /// Where the button stands over the list; its distance to the edges stays the
  /// same. At [AlignmentDirectional.bottomEnd] it leaves the middle free, for
  /// rows with buttons of their own.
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
  /// [ClayLocalizations.newCount].
  final String Function(int count)? newLabel;

  /// This part's style, over [ClayThemeData.followEndStyle].
  ///
  /// Reads only `motion` and `padding`: the button's distance to the edges, for
  /// a page whose column stands further in than this part's own.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final semanticLabel = this.semanticLabel ?? words.followEndLabel;
    final newLabel = this.newLabel ?? ClayLocalizations.of(context).newCount;
    final motion = ClayTheme.of(context).motion;
    final inset =
        (style?.padding ?? ClayTheme.of(context).followEndStyle?.padding)
            ?.resolve(const {}) ??
        const EdgeInsets.all(ClaySpacing.medium);
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          ClayTheme.of(context).followEndStyle?.motion ??
          motion.panel,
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
                      ClayTheme.of(context).followEndStyle?.motion ??
                      motion.panel,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  transitionBuilder: (context, swap, child) =>
                      ClaySettle(presence: swap.presence, child: child),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? ClayIconButton(
                          icon: clayGlyph(context, RawGlyph.expand),
                          tooltip: semanticLabel,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: semanticLabel,
                          child: ClayButton(
                            icon: clayGlyph(context, RawGlyph.expand),
                            onPressed: details.toEnd,
                            child: Text(newLabel(newCount)),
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
