import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';
import 'swap.dart';

/// A list that stays at its end while rows are added, such as a chat or a log.
/// When the user scrolls away, it stays there and shows a button back to the
/// end.
///
/// The newest row must be the last.
///
/// ```dart
/// AntFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
///
/// {@category Data}
class AntFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const AntFollowEnd({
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

  /// The style of the button, over [AntThemeData.followEndStyle]. `padding` is
  /// the space around it. Also uses `motion`, for the scrolling to the end.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final edges =
        (style?.padding ?? AntTheme.of(context).followEndStyle?.padding)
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
          AntTheme.of(context).followEndStyle?.motion ??
          const RawMotion.timed(duration: antSlow, curve: antEaseInOut),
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
                  motion: antChangeMotion,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  // From the edge it stands at.
                  transitionBuilder: (context, swap, child) => AntRise(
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
    final layers = [style, AntTheme.of(context).followEndStyle];
    return RawButton(
      onPressed: details.toEnd,
      semanticLabel: count == null ? name : '$count, $name',
      mouseCursor: AntPart.cursor(layers),
      builder: (context, states, _) {
        final part = AntPart(context, layers, states);
        final c = part.colors;
        final ink = part.ink(
          part.pick(c.text, c.primary.hover, c.primary.active),
        );
        final side = part.isMobile ? 40.0 : part.metrics.controlHeightLarge;
        final least = part.look.minimumSize;
        return AntPressable(
          // What is drawn stands at the edge, not the room for a finger.
          alignment: details.alignment,
          child: part.surface(
            AntFace(
              fill: c.elevated,
              line: part.pick(c.border, c.primary.hover, c.primary.active),
              radius: part.roundEnd,
              shadows: AntElevation.floating.shadows(isDark: c.isDark),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? side,
                minHeight: least?.height ?? side,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: count == null ? 8 : 16,
                  vertical: 8,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: AntWords(
                    style: part.text(part.type.base, ink),
                    icon: part.iconInk(ink),
                    iconSize: part.look.iconSize ?? 16,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AntIcon(AntIcons.arrowDownOutlined),
                        Flexible(
                          child: AntSwap<String?>(
                            value: count,
                            builder: (context, count) => count == null
                                ? const SizedBox.shrink()
                                : Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 8,
                                    ),
                                    child: Text(count),
                                  ),
                          ),
                        ),
                      ],
                    ),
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
      ..add(IntProperty('newCount', newCount))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
