import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'rolled.dart';

/// Keeps a list at its end while new rows come in, as in a chat or a log. When
/// the user scrolls away it stays where it is, and a button at the bottom goes
/// back to the newest row, with the number of new ones. The user can let go
/// with the wheel, a finger, the keyboard, the scroll bar or by selecting text.
/// With Reduce Motion the list is at its new end at once.
///
/// In a chat, [keepInView] lets the user read a long answer from its start: the
/// list stops once the question is at the top.
///
/// ```dart
/// StreamlineFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class StreamlineFollowEnd extends StatelessWidget {
  /// Follows the end of [child], which [controller] scrolls.
  const StreamlineFollowEnd({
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

  /// The key of a row that mustn't scroll out at the top, as the last question
  /// in a chat. A new key follows the end again. Null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button stands over the list. [AlignmentDirectional.bottomEnd]
  /// leaves the middle free, for rows with buttons of their own.
  final AlignmentGeometry alignment;

  /// The number of rows that came since the list let go of its end
  /// ([onFollowingChanged]); 0 shows no number.
  final int newCount;

  /// Called when the list lets go of its end, and when it follows it again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null uses
  /// `RawWidgetsLocalizations.followEndLabel`, in the user's language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null uses
  /// `RawWidgetsLocalizations.newCountLabel`, in the user's language.
  final String Function(int count)? newLabel;

  /// Its style, over [StreamlineThemeData.followEndStyle]. Uses only `motion`,
  /// and `padding` for the distance of the button from the edges.
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        theme.followEndStyle?.motion ??
        RawMotion.timed(
          duration: theme.motion.release,
          curve: Curves.easeInOut,
        );
    final inset =
        (style?.padding ?? theme.followEndStyle?.padding)?.resolve(const {}) ??
        const EdgeInsets.all(12);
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
                  transitionBuilder: (context, details, child) => Rolled(
                    presence: details.presence,
                    way: Rolling.key,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? StreamlineIconButton(
                          icon: const StreamlineIcon(StreamlineIcons.arrowDown),
                          semanticLabel: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: StreamlineButton(
                            icon: const StreamlineIcon(
                              StreamlineIcons.arrowDown,
                            ),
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
        DiagnosticsProperty<StreamlineStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
