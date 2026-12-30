import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';
import 'swap.dart';

/// Keeps a list at its end while rows are added, as in a chat or a log. When
/// somebody scrolls away from it, it stays there and shows a button that goes
/// to the newest row.
///
/// In a chat, [keepInView] keeps the start of a long answer visible.
///
/// ```dart
/// NothingFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
///
/// {@category Containers}
class NothingFollowEnd extends StatelessWidget {
  /// Follows the end of [child], which scrolls with [controller].
  const NothingFollowEnd({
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

  /// A vertical scroll view with the newest row last.
  final Widget child;

  /// The key of a row that stays visible, such as the last question of a chat.
  /// Null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is over the list. Use [AlignmentDirectional.bottomEnd] if
  /// the rows have buttons in the middle.
  final AlignmentGeometry alignment;

  /// How many rows were added since the list stopped following its end; 0 shows
  /// no number. Count them with [onFollowingChanged].
  final int newCount;

  /// Called when the list stops following its end, and when it follows it
  /// again.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null takes
  /// [RawWidgetsLocalizations.followEndLabel], in the app's language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null takes
  /// [RawWidgetsLocalizations.newCountLabel].
  final String Function(int count)? newLabel;

  /// The style of the button, over [NothingThemeData.followEndStyle].
  /// [RawStyle.padding] is its distance from the edges of the list, and
  /// [RawStyle.motion] is how the list scrolls to its end.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final edges =
        (style?.padding ?? NothingTheme.of(context).followEndStyle?.padding)
            ?.resolve(const {});
    final count = newCount > 0
        ? (newLabel ?? words.newCountLabel)(newCount)
        : null;
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          NothingTheme.of(context).followEndStyle?.motion ??
          const RawMotion.timed(
            duration: Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          ),
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: Padding(
              padding: edges ?? const EdgeInsets.all(12),
              child: Align(
                alignment: details.alignment,
                child: RawSwap<bool>(
                  value: details.isFollowing,
                  motion: nothingChangeMotion,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  // From the edge it stands at.
                  transitionBuilder: (context, swap, child) => NothingRise(
                    presence: swap.presence,
                    rise: details.alignment.y < 0 ? -8 : 8,
                    child: child,
                  ),
                  builder: (context, following) => following
                      ? const SizedBox.shrink()
                      : _button(context, details, name, count),
                ),
              ),
            ),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _button(
    BuildContext context,
    RawFollowEndDetails details,
    String name,
    String? count,
  ) {
    final layers = [style, NothingTheme.of(context).followEndStyle];
    return RawButton(
      onPressed: details.toEnd,
      semanticLabel: count == null ? name : '$count, $name',
      mouseCursor: NothingPart.cursor(layers),
      builder: (context, states, _) {
        final part = NothingPart(context, layers, states);
        final c = part.colors;
        final ink = part.ink(c.ink);
        final least = part.look.minimumSize;
        return NothingPressable(
          // What is drawn stands at the edge, not the room for a finger.
          alignment: details.alignment,
          child: part.surface(
            NothingFace(
              fill: part.over(c.menu),
              radius: part.corners.control,
              lift: 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? part.height,
                minHeight: least?.height ?? part.height,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: count == null ? 10 : 13,
                  vertical: 8,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: nothingWords(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const NothingIcon(NothingIcons.arrowDown),
                        Flexible(
                          child: NothingSwap<String?>(
                            value: count,
                            builder: (context, count) => count == null
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 7,
                                    ),
                                    child: Text(count),
                                  ),
                          ),
                        ),
                      ],
                    ),
                    style: part.text(
                      NothingTheme.of(context).textTheme.label,
                      ink,
                    ),
                    icon: part.iconInk(ink),
                    iconSize: part.look.iconSize ?? 20,
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
