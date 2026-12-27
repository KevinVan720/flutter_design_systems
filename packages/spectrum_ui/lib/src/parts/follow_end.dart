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
/// SpectrumFollowEnd(
///   controller: scroll,
///   newCount: unread,
///   child: ListView(controller: scroll, children: messages),
/// )
/// ```
///
/// {@category Containers}
class SpectrumFollowEnd extends StatelessWidget {
  /// Follows the end of [child], scrolled by [controller].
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

  /// The controller [child] scrolls on.
  final ScrollController controller;

  /// Any vertical scroll view on [controller], its newest row last.
  final Widget child;

  /// The key of the row that following doesn't push out of the view, the last
  /// question of a chat; the next question's key follows anew. Null: the list
  /// always follows its end, as a log or a feed does.
  final GlobalKey? keepInView;

  /// Where the button stands over the list, as far from every edge. At
  /// [AlignmentDirectional.bottomEnd] it leaves the middle free, for rows with
  /// buttons of their own.
  final AlignmentGeometry alignment;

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

  /// The button's look over [SpectrumThemeData.followEndStyle]: every value of
  /// [SpectrumStyle], with [RawStyle.padding] for its distance to the list's
  /// edges and [RawStyle.motion] for the way the list goes to its end.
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
