import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/outline.dart';
import '../face/surface.dart';
import '../face/touch.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'growing.dart' show HyperMenuOpened;
import 'row_face.dart' show hyperRowChosen, hyperRowHover;
import 'row_layout.dart';

/// A row of a list: something before it, a line or two of words and something
/// after them.
///
/// It stands on a card ([HyperListGroup]) and gets darker from side to side
/// under a finger. With [showChevron] an arrow at its end says that it opens a
/// page. A [HyperListTile.choice] opens a choice, a [HyperListTile.link] does
/// something at once, and a [HyperListTile.hint] says something about the page.
///
/// ```dart
/// HyperListTile(
///   title: const Text('Proof the studio map'),
///   subtitle: const Text('Open studio'),
///   trailing: const Text('2h'),
///   onTap: openTask,
/// )
/// ```
///
/// {@category Containers}
class HyperListTile extends StatelessWidget {
  /// A row that says [title].
  const HyperListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.showChevron = false,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : _kind = _RowKind.row;

  /// A row that opens a choice, with what is chosen, [value], and a double
  /// arrow at its end.
  const HyperListTile.choice({
    super.key,
    required this.title,
    Widget? value,
    this.subtitle,
    this.leading,
    this.onTap,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : _kind = _RowKind.choice,
       trailing = value,
       showChevron = false,
       selected = false,
       onLongPress = null;

  /// A row that does something at once, its words in the accent.
  const HyperListTile.link({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : _kind = _RowKind.link,
       showChevron = false,
       selected = false,
       onLongPress = null;

  /// A line that says something about the page under it, on a grey piece of its
  /// own and in smaller words: "Finish setting up".
  const HyperListTile.hint({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.showChevron = true,
    this.onTap,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  }) : _kind = _RowKind.hint,
       subtitle = null,
       selected = false,
       enabled = true,
       onLongPress = null;

  final _RowKind _kind;

  /// Its first line.
  final Widget title;

  /// Its second line.
  final Widget? subtitle;

  /// What stands before the words.
  final Widget? leading;

  /// What stands after them.
  final Widget? trailing;

  /// Whether an arrow stands at its end: it opens a page.
  final bool showChevron;

  /// Called on a press; null for a row that is not pressed.
  final VoidCallback? onTap;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it is the one chosen.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// What a screen reader says in place of its words.
  final String? semanticLabel;

  /// Its focus when it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states when it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [HyperThemeData.listTileStyle]: the feel, the face, the
  /// words, the icons, the corner, the padding, the least size and the cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).listTileStyle];
    if (onTap == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          HyperPart(context, layers, {
            if (selected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
        ),
      );
    }
    // A control in the row keeps a node of its own, which a screen reader
    // reaches apart: a press there isn't a press on the row.
    final alone = leading == null && trailing == null;
    return RawButton(
      onPressed: enabled ? onTap ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      mergeSemantics: alone,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) {
        final row = _row(HyperPart(context, layers, states));
        // The room round a target makes one node of all that is in it.
        return alone ? HyperPressable(child: row) : HyperTouch(child: row);
      },
    );
  }

  Widget _row(HyperPart part) => _Row(tile: this, part: part);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

enum _RowKind { row, choice, link, hint }

class _Row extends StatelessWidget {
  const _Row({required this.tile, required this.part});

  final HyperListTile tile;
  final HyperPart part;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final type = part.theme.textTheme;
    final least = part.look.minimumSize;
    final place = HyperRowPlace.of(context);
    final second = tile.subtitle;
    final hint = tile._kind == _RowKind.hint;
    final mark = tile.showChevron
        ? HyperRowArrow(isFirm: hint)
        : tile._kind == _RowKind.choice
        ? const HyperRowArrow(opensChoice: true)
        : null;
    final end = tile.trailing;
    final value = part.isDisabled ? c.inkOff : c.inkFaint;
    // While its choice is open it stays pressed, and the choice stands where
    // its value did.
    final opened = tile._kind == _RowKind.choice
        ? HyperMenuOpened.maybeOf(context)
        : null;
    Widget fades(Widget child) => opened == null
        ? child
        : FadeTransition(opacity: opened.rest, child: child);
    final words = end == null
        ? null
        : DefaultTextStyle(
            style: type.secondary.copyWith(
              color: value,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            textAlign: TextAlign.end,
            child: end,
          );
    return HyperSurface(
      states: {
        ...part.states,
        if (opened?.isOpen ?? false) WidgetState.pressed,
      },
      feel: part.feel,
      // Under a finger a row gets darker than one whose choice is open.
      pressBy: opened?.isOpen ?? false ? 1 : 1.55,
      hoverBy: hint ? 1 : hyperRowHover,
      corners: part.isFocused || hint ? HyperRoundedCorners.all : place.corners,
      face: part
          .face(
            HyperFace(
              radius: hint ? 12 : 20,
              fill: hint
                  ? switch (part.ground) {
                      HyperGroundKind.page ||
                      HyperGroundKind.card => Color.alphaBlend(
                        c.wash.withValues(alpha: 0.067),
                        c.card,
                      ),
                      _ => part.ground.fillColor(c),
                    }
                  : tile.selected
                  ? Color.alphaBlend(
                      c.wash.withValues(alpha: hyperRowChosen),
                      c.card,
                    )
                  : c.card.withValues(alpha: 0),
              lineGap: -2.5,
            ),
            rim: false,
          )
          .copyWith(edgeWidth: 0),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height(hint ? 50 : 56),
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsets.symmetric(
              horizontal: 16,
              // Rows of large text stand further apart.
              vertical: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.5)
                  .scale(
                    second == null
                        ? 9
                        : 14.7 + part.theme.density.heightDelta / 2,
                  ),
            ),
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: part.iconInk(c.ink), size: 24),
            child: HyperRowLayout(
              lead: tile.leading,
              words: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  DefaultTextStyle(
                    style: part.text(
                      hint
                          ? type.secondary.copyWith(
                              fontSize: 15,
                              height: 20 / 15,
                            )
                          : type.bodyStrong,
                      part.ink(switch (tile._kind) {
                        _RowKind.link => part.accent,
                        _ => c.ink,
                      }),
                    ),
                    child: tile.title,
                  ),
                  if (second != null)
                    DefaultTextStyle(
                      style: type.secondary.copyWith(
                        color: part.isDisabled ? c.inkOff : c.inkMuted,
                        height: 16 / type.secondary.fontSize!,
                      ),
                      child: second,
                    ),
                ],
              ),
              end: mark == null
                  ? words
                  : words == null
                  ? mark
                  : fades(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: words),
                          const SizedBox(width: 7),
                          mark,
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The arrow at the end of a row that opens a page, or the double one of a row
/// that opens a choice. Not exported.
class HyperRowArrow extends StatelessWidget {
  /// The arrow.
  const HyperRowArrow({
    super.key,
    this.opensChoice = false,
    this.isFirm = false,
  });

  /// Whether it is the double one.
  final bool opensChoice;

  /// Whether it is darker and thicker, as on a hint.
  final bool isFirm;

  @override
  Widget build(BuildContext context) => HyperIcon(
    opensChoice ? HyperIcons.updown : HyperIcons.go,
    size: opensChoice ? 18.5 : 14,
    weight: isFirm ? 2.1 : 1.5,
    color: isFirm
        ? HyperTheme.of(context).colors.inkMuted
        : HyperTheme.of(context).colors.mark,
    applyTextScaling: false,
  );
}

/// Of [block], the corners of a place that holds several rows, those of its
/// first and its last row. Not exported.
HyperRoundedCorners hyperRowCorners(
  HyperRoundedCorners block, {
  required bool isFirst,
  required bool isLast,
}) => switch ((isFirst && block.topLeft, isLast && block.bottomLeft)) {
  (true, true) => HyperRoundedCorners.all,
  (true, false) => HyperRoundedCorners.top,
  (false, true) => HyperRoundedCorners.bottom,
  (false, false) => HyperRoundedCorners.none,
};

/// Where a row stands in its group: the first and the last one have the
/// card's corners. Not exported.
class HyperRowPlace extends InheritedWidget {
  /// [child] with these [corners].
  const HyperRowPlace({super.key, required this.corners, required super.child});

  /// The row's round corners.
  final HyperRoundedCorners corners;

  static const HyperRowPlace _alone = HyperRowPlace(
    corners: HyperRoundedCorners.none,
    child: SizedBox.shrink(),
  );

  /// The place of the row at [context].
  static HyperRowPlace of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperRowPlace>() ?? _alone;

  @override
  bool updateShouldNotify(HyperRowPlace old) => corners != old.corners;
}
