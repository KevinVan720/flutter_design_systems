import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'localizations.dart';
import 'shared/glyph_slot.dart';
import 'shared/settle.dart';
import 'theme.dart';

/// Keeps a list at its end while new rows come in, as in a chat or a log. When
/// the user scrolls away it stops, and a button goes back to the end and tells
/// how many rows are new.
///
/// In a chat, set [keepInView] so that a long answer can be read from its
/// start.
///
/// ```dart
/// ClayFollowEnd(controller: scroll, newCount: unread, child:
/// ListView(controller: scroll, children: messages))
/// ```
class ClayFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end, which scrolls with [controller].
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

  /// The scroll controller of [child].
  final ScrollController controller;

  /// The list, with the newest row last.
  final Widget child;

  /// The key of a row that stays in view, such as the last question of a chat:
  /// the list stops when that row is at the top. Null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is over the list. With [AlignmentDirectional.bottomEnd]
  /// it leaves the middle free.
  final AlignmentGeometry alignment;

  /// How many rows came since the user scrolled away; 0 shows no number.
  final int newCount;

  /// Called with false when the user scrolls away from the end, and with true
  /// when the list follows it again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null uses a text in the user's
  /// language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null uses a text in the
  /// user's language.
  final String Function(int count)? newLabel;

  /// The style; it overrides [ClayThemeData.followEndStyle]. Uses only `motion`
  /// and `padding`, which is the distance of the button from the edges.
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
