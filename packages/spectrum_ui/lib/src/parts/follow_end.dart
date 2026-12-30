import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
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
/// SpectrumFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
///
/// {@category Containers}
class SpectrumFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const SpectrumFollowEnd({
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

  /// The style of the button, over [SpectrumThemeData.followEndStyle].
  /// `padding` is the space around it. Also uses `motion`, for the scrolling to
  /// the end.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final name = semanticLabel ?? words.followEndLabel;
    final edges =
        (style?.padding ?? SpectrumTheme.of(context).followEndStyle?.padding)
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
          SpectrumTheme.of(context).followEndStyle?.motion ??
          const RawMotion.timed(
            duration: Duration(milliseconds: 250),
            curve: spectrumEaseOut,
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
                  motion: spectrumChangeMotion,
                  sizeMotion: RawMotion.none,
                  alignment: details.alignment,
                  clipBehavior: Clip.none,
                  // From the edge it stands at.
                  transitionBuilder: (context, swap, child) => SpectrumRise(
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
    final layers = [style, SpectrumTheme.of(context).followEndStyle];
    return RawButton(
      onPressed: details.toEnd,
      semanticLabel: count == null ? name : '$count, $name',
      mouseCursor: SpectrumPart.cursor(layers),
      builder: (context, states, _) {
        final part = SpectrumPart(context, layers, states);
        final c = part.colors;
        final ink = part.ink(c.body);
        final least = part.look.minimumSize;
        return SpectrumPressable(
          // What is drawn stands at the edge, not the room for a finger.
          alignment: details.alignment,
          child: part.surface(
            SpectrumFace(
              fill: part.isActive ? c.gray[100] : c.layer2,
              line: c.gray[200],
              radius: double.infinity,
              elevation: SpectrumElevation.elevated,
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
                  child: SpectrumWords(
                    style: part.text(spectrumWeight(part.words, 500), ink),
                    icon: part.iconInk(ink),
                    iconSize: part.look.iconSize ?? part.line,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RotatedBox(
                          quarterTurns: 1,
                          child: SpectrumMark(
                            SpectrumMarks.arrow100,
                            width: part.px(10),
                          ),
                        ),
                        Flexible(
                          child: SpectrumSwap<String?>(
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
