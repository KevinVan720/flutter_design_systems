import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/outline.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'row_layout.dart';

/// A row of a list: something before it, a line or two of words and something
/// after them.
///
/// It stands on a card ([HyperListGroup]) and gets darker from side to side
/// under a finger. With [showArrow] an arrow at its end says that it opens a
/// page.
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
    this.showArrow = false,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// Its first line.
  final Widget title;

  /// Its second line.
  final Widget? subtitle;

  /// What stands before the words.
  final Widget? leading;

  /// What stands after them.
  final Widget? trailing;

  /// Whether an arrow stands at its end: it opens a page.
  final bool showArrow;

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

  /// Its look over [HyperThemeData.listTileStyle]: the levers, the face, the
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
    return RawButton(
      onPressed: enabled ? onTap ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      selected: selected,
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: HyperPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) =>
          HyperPressable(child: _row(HyperPart(context, layers, states))),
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
    final arrow = tile.showArrow;
    final end = tile.trailing;
    final value = part.isDisabled ? c.inkOff : c.inkFaint;
    return HyperSurface(
      states: part.states,
      feel: part.feel,
      corners: part.isFocused ? HyperCorners.all : place.corners,
      face: part
          .face(
            HyperFace(
              fill: tile.selected
                  ? Color.alphaBlend(c.wash.withValues(alpha: 0.06), c.card)
                  : c.card.withValues(alpha: 0),
              lineGap: -5,
            ),
          )
          .copyWith(edgeWidth: 0),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height(56),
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
                        : 15.5 + part.theme.density.heightDelta / 2,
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
                children: [
                  DefaultTextStyle(
                    style: part.text(type.bodyStrong, part.ink(c.ink)),
                    child: tile.title,
                  ),
                  if (second != null)
                    DefaultTextStyle(
                      style: type.secondary.copyWith(
                        color: part.isDisabled ? c.inkOff : c.inkMuted,
                      ),
                      child: second,
                    ),
                ],
              ),
              end: end == null && !arrow
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (end != null)
                          Flexible(
                            child: DefaultTextStyle(
                              style: type.secondary.copyWith(
                                color: value,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                              textAlign: TextAlign.end,
                              child: end,
                            ),
                          ),
                        if (arrow) ...[
                          SizedBox(width: end == null ? 0 : 8),
                          const HyperRowArrow(),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The arrow at the end of a row that opens a page. Not exported.
class HyperRowArrow extends StatelessWidget {
  /// The arrow.
  const HyperRowArrow({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 4),
    child: HyperIcon(
      HyperIcons.go,
      size: 15,
      color: HyperTheme.of(context).colors.mark,
      applyTextScaling: false,
    ),
  );
}

/// Where a row stands in its group: the first and the last one have the
/// card's corners. Not exported.
class HyperRowPlace extends InheritedWidget {
  /// [child] with these [corners].
  const HyperRowPlace({super.key, required this.corners, required super.child});

  /// The row's round corners.
  final HyperCorners corners;

  static const HyperRowPlace _alone = HyperRowPlace(
    corners: HyperCorners.none,
    child: SizedBox.shrink(),
  );

  /// The place of the row at [context].
  static HyperRowPlace of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperRowPlace>() ?? _alone;

  @override
  bool updateShouldNotify(HyperRowPlace old) => corners != old.corners;
}
