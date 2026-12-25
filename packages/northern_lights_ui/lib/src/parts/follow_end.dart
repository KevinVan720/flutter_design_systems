import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'rise.dart';
import 'swap.dart';

/// Keeps a list at its end while rows come in there (a chat, a log, a live
/// feed), and leaves it alone once its reader looks elsewhere; a small piece
/// over its foot then goes back to the newest row, with the count of those
/// that came since. The list glides to each new end.
///
/// The reader lets go with the wheel, a finger, a key, the scroll bar or by
/// dragging over the text with a mouse. Under Reduce Motion the list stands at
/// its new end at once.
///
/// In a chat, [keepInView] lets a long answer be read from its start: the list
/// stands still once the question is at the top.
///
/// ```dart
/// AuroraFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
///
/// {@category Containers}
class AuroraFollowEnd extends StatelessWidget {
  /// Follows the end of [child], scrolled by [controller].
  const AuroraFollowEnd({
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
  /// question of a chat; the next question's key follows anew. Null: the list
  /// always follows its end, as a log or a feed does.
  final GlobalKey? keepInView;

  /// How many rows came since the reader let go of the end
  /// ([onFollowingChanged]); 0 shows no count.
  final int newCount;

  /// Told when the list lets go of its end, and when it follows again.
  final ValueChanged<bool>? onFollowingChanged;

  /// What a screen reader calls the button; null:
  /// [RawWidgetsLocalizations.followEndLabel], in the reader's language.
  final String? semanticLabel;

  /// The words on the button for a count of new rows; null:
  /// [RawWidgetsLocalizations.newCountLabel].
  final String Function(int count)? newLabel;

  /// The button's look over [AuroraThemeData.followEndStyle]: every value of
  /// [AuroraStyle], and [RawStyle.motion] for the way the list goes to its end.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final count = newCount > 0
        ? (newLabel ?? words.newCountLabel)(newCount)
        : null;
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          AuroraTheme.of(context).followEndStyle?.motion ??
          const RawMotion.timed(
            duration: Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          ),
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 12,
            child: Center(
              child: RawSwap<bool>(
                value: details.isFollowing,
                motion: auroraChangeMotion,
                sizeMotion: RawMotion.none,
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none,
                transitionBuilder: (context, swap, child) =>
                    AuroraRise(presence: swap.presence, rise: 8, child: child),
                builder: (context, following) => following
                    ? const SizedBox.shrink()
                    : _button(context, details.toEnd, name, count),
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
    VoidCallback toEnd,
    String name,
    String? count,
  ) {
    final layers = [style, AuroraTheme.of(context).followEndStyle];
    return RawButton(
      onPressed: toEnd,
      semanticLabel: count == null ? name : '$count, $name',
      mouseCursor: AuroraPart.cursor(layers),
      builder: (context, states, _) {
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final ink = part.ink(c.ink);
        final least = part.look.minimumSize;
        return AuroraPressable(
          child: part.surface(
            AuroraFace(
              fill: part.isOver ? part.raisedOver : c.float,
              hairline: 0.09,
              radius: auroraRound,
              lift: 10,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: least?.width ?? 36,
                minHeight: least?.height ?? 36,
              ),
              child: Padding(
                padding: part.padding(
                  EdgeInsets.symmetric(
                    horizontal: count == null ? 10 : 13,
                    vertical: 8,
                  ),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: auroraWords(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AuroraIcon(AuroraIcons.arrowDown),
                        Flexible(
                          child: AuroraSwap<String?>(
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
                      AuroraTheme.of(context).textTheme.label,
                      ink,
                    ),
                    icon: part.iconInk(ink),
                    iconSize: part.look.iconSize ?? 16,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
