import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/typed.dart';
import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';

/// Keeps a list at its newest row while rows are added, as in a chat.
///
/// Once the reader scrolls away, the list stays where it is and a button leads
/// back to the end.
///
/// ```dart
/// TermFollowEnd(controller: scroll, newCount: unread, child:
/// ListView(controller: scroll, children: messages))
/// ```
class TermFollowEnd extends StatelessWidget {
  /// Keeps [child] at its end.
  const TermFollowEnd({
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

  /// The key of a row that stays in view while the list follows, such as the
  /// last question of a chat; null always follows the end.
  final GlobalKey? keepInView;

  /// Where the button is. At [AlignmentDirectional.bottomEnd] it is only an
  /// arrow until there are new rows.
  final AlignmentGeometry alignment;

  /// How many rows are new since the reader scrolled away; 0 shows no number.
  final int newCount;

  /// Called with whether the list follows its end when that changes. Start
  /// counting [newCount] when it is false.
  final ValueChanged<bool>? onFollowingChanged;

  /// The name of the button for a screen reader; null takes one in the app's
  /// language.
  final String? semanticLabel;

  /// The label of the button for a number of new rows; null takes one in the
  /// app's language.
  final String Function(int count)? newLabel;

  /// Its style, over [TermComponentThemes.followEnd]. `padding` is the space
  /// around the button.
  ///
  /// Uses only `padding` and `motion`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final semanticLabel =
        this.semanticLabel ?? termSmall(context, words.followEndLabel);
    final newLabel = this.newLabel ?? words.newCountLabel;
    final theme = TermTheme.of(context);
    final name = newCount == 0 ? semanticLabel : newLabel(newCount);
    final inset =
        (style?.padding ?? TermTheme.of(context).components.followEnd?.padding)
            ?.resolve(const {}) ??
        EdgeInsets.zero;
    return RawFollowEnd(
      controller: controller,
      keepInView: keepInView,
      alignment: alignment,
      onFollowingChanged: onFollowingChanged,
      motion:
          style?.motion ??
          TermTheme.of(context).components.followEnd?.motion ??
          RawMotion.none,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: Padding(
              padding: inset,
              child: LayoutBuilder(
                builder: (context, room) {
                  // In a corner, or where its words need a second line, they
                  // would hide what is read there: the arrow alone says it too.
                  final grid = context.termGrid;
                  final words = '${theme.glyphs.down} $name';
                  final fits =
                      (newCount > 0 ||
                          details.alignment
                                  .resolve(Directionality.of(context))
                                  .x ==
                              0) &&
                      grid.widthOf(words) + grid.cols(4) <= room.maxWidth;
                  return CustomSingleChildLayout(
                    delegate: _OnCell(
                      details.alignment.resolve(Directionality.of(context)),
                      grid.cellWidth,
                      Directionality.of(context),
                    ),
                    child: RawSwap<bool>(
                      value: details.isFollowing,
                      motion:
                          style?.motion ??
                          TermTheme.of(context).components.followEnd?.motion ??
                          termTypingOf(context),
                      sizeMotion: RawMotion.none,
                      alignment: details.alignment,
                      clipBehavior: Clip.none,
                      transitionBuilder: (context, swap, child) =>
                          TermTyped(presence: swap.presence, child: child),
                      builder: (context, following) => following
                          ? const SizedBox.shrink()
                          : Semantics(
                              hint: newCount == 0 ? null : semanticLabel,
                              child: ColoredBox(
                                color: theme.background,
                                child: TermButton(
                                  label: Text(
                                    fits ? words : theme.glyphs.down,
                                    semanticsLabel: name,
                                  ),
                                  onPressed: details.toEnd,
                                ),
                              ),
                            ),
                    ),
                  );
                },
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
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}

// Where [alignment] says, moved to the start of the nearest cell: the button
// then hides whole letters of a row, never half of one.
class _OnCell extends SingleChildLayoutDelegate {
  const _OnCell(this.alignment, this.cell, this.direction);

  final Alignment alignment;
  final double cell;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final at = alignment.alongOffset(size - childSize as Offset);
    final room = size.width - childSize.width;
    double onCell(double x) {
      final nearest = (x / cell).roundToDouble() * cell;
      // The width of words can carry a hair more than whole cells.
      return nearest <= room + .01 ? math.min(nearest, room) : nearest - cell;
    }

    return Offset(
      direction == TextDirection.ltr
          ? onCell(at.dx)
          : room - onCell(room - at.dx),
      at.dy,
    );
  }

  @override
  bool shouldRelayout(_OnCell old) =>
      old.alignment != alignment ||
      old.cell != cell ||
      old.direction != direction;
}
