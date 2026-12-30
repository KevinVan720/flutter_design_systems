import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'glyphs.dart';
import 'helpers/coming.dart';
import 'theme.dart';

/// Keeps a list at its end while new rows come in, as in a chat or a log. When
/// the user scrolls away it stops, and a button goes back to the end and tells
/// how many rows are new.
///
/// In a chat, set [keepInView] so that a long answer can be read from its
/// start.
///
/// ```dart
/// NeumorphicFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class NeumorphicFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end, which scrolls with [controller].
  const NeumorphicFollowEnd({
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

  /// The style; it overrides [NeumorphicThemeData.followEndStyle]. Uses only
  /// `motion` and `padding`, which is the distance of the button from the
  /// edges.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        theme.followEndStyle?.motion ??
        RawMotion.timed(
          duration: theme.motion.travel,
          curve: theme.motion.standard,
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
                  transitionBuilder: (context, details, child) =>
                      NeumorphicComing(
                        presence: details.presence,
                        from: 0,
                        shift: .3,
                        child: child,
                      ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? NeumorphicIconButton(
                          const Icon(NeumorphicGlyphs.chevronDown),
                          semanticLabel: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: NeumorphicButton(
                            icon: const Icon(NeumorphicGlyphs.chevronDown),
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
