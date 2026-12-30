import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'acts.dart';
import 'component_themes.dart';
import 'controls.dart';
import 'parts/steps.dart';
import 'theme.dart';
import 'tokens.dart';

/// Keeps a list at its end while new rows come in, such as in a chat or a log.
///
/// It stops when somebody scrolls back, and shows a button that goes to the end
/// again. In a chat, give the last question to [keepInView]: a long answer can
/// then be read from its start.
///
/// ```dart
/// RetroDesktopFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
class RetroDesktopFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const RetroDesktopFollowEnd({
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

  /// The list, with its newest row last.
  final Widget child;

  /// The key of a row that stays in view, such as the last question of a chat;
  /// null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is.
  final AlignmentGeometry alignment;

  /// How many rows are new since the list stopped following, on the button; 0
  /// shows no number.
  final int newCount;

  /// Called when the list stops following its end, and when it follows again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null takes one in the app's
  /// language.
  final String? semanticLabel;

  /// Writes the number of new rows on the button; null writes it in the app's
  /// language.
  final String Function(int count)? newLabel;

  /// Its style, over [RetroDesktopThemeData.followEndTheme]. Uses only `motion`
  /// and `padding`, the space between the button and the edges.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final way = semanticLabel ?? words.followEndLabel;
    final motion =
        style?.motion ??
        t.followEndTheme.motion ??
        retroDesktopPace(t.motion.move);
    final inset =
        (style?.padding ?? t.followEndTheme.padding)?.resolve(const {}) ??
        const EdgeInsets.all(RetroDesktopSpacing.s8);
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
                  transitionBuilder: (context, swap, child) =>
                      RetroDesktopDissolve(
                        presence: swap.presence,
                        covered: swap.isAhead ? null : () => swap.covered,
                        child: child,
                      ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : newCount == 0
                      ? RetroDesktopIconButton(
                          const RetroDesktopTriangleMark(AxisDirection.down),
                          semanticLabel: way,
                          onPressed: details.toEnd,
                        )
                      : Semantics(
                          hint: way,
                          child: RetroDesktopButton(
                            Text((newLabel ?? words.newCountLabel)(newCount)),
                            icon: const RetroDesktopTriangleMark(
                              AxisDirection.down,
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
