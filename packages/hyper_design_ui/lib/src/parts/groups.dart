import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../face/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pill_row.dart';
import 'row_face.dart' show hyperRowHover;
import 'segmented.dart';

// What a group's pieces lie in: one long [face].
Widget _tray(
  HyperPart part,
  HyperFace face, {
  required List<Widget> children,
  required bool expanded,
}) => HyperReach(
  child: HyperSurface(
    feel: part.feel,
    face: part.rimmed(face),
    child: Padding(
      // Over and under a piece the face's rim is part of it, so that a finger
      // finds it.
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: HyperPillRow(
        index: -1,
        pill: (context, held) => const SizedBox.shrink(),
        equal: true,
        expand: expanded,
        stacks: true,
        children: children,
      ),
    ),
  ),
);

// One piece of a group: its words, its icon or both, on [face].
Widget _piece(
  HyperPart part,
  HyperFace face, {
  required String label,
  required Widget? icon,
  required bool iconOnly,
  required Color ink,
  double hoverBy = 1,
  bool washes = true,
}) {
  final alone = iconOnly && icon != null;
  final words = Text(label, textAlign: TextAlign.center);
  return HyperPressable(
    minSize: Size.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: part.surface(
        face,
        rim: false,
        hoverBy: hoverBy,
        washes: washes,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.height(39) - 6,
            minWidth: part.height(39) - 2,
          ),
          child: Padding(
            padding: alone
                ? EdgeInsets.zero
                : part.padding(const EdgeInsets.symmetric(horizontal: 15)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: HyperWords(
                style: part.text(part.theme.textTheme.control, ink),
                textAlign: TextAlign.center,
                child: IconTheme.merge(
                  data: IconThemeData(size: part.look.iconSize ?? 20),
                  child: icon == null
                      ? words
                      : alone
                      ? icon
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            icon,
                            const SizedBox(width: 6),
                            Flexible(child: words),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A button of a [HyperButtonGroup].
///
/// {@category Actions}
@immutable
class HyperButtonGroupItem {
  /// A button called [label].
  const HyperButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its label, which a screen reader reads where only the icon is shown.
  final String label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// The icon before the label, or in place of it.
  final Widget? icon;
}

/// Buttons that belong together, such as cut, copy and paste. They are below
/// each other where they don't fit. For a choice, use a [HyperSegmentedButton]
/// or a [HyperToggleGroup].
///
/// ```dart
/// HyperButtonGroup(
///   semanticLabel: 'Edit',
///   items: [
///     HyperButtonGroupItem(label: 'Cut', onPressed: cut),
///     HyperButtonGroupItem(label: 'Copy', onPressed: copy),
///     HyperButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class HyperButtonGroup extends StatelessWidget {
  /// A group with [items].
  const HyperButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<HyperButtonGroupItem> items;

  /// Whether only the icons are shown, where a button has one.
  final bool iconsOnly;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.buttonStyle]: the background, the text and
  /// the icons of the buttons, the space inside and the mouse cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).buttonStyle];
    final group = HyperPart(context, layers, const {});
    final face = HyperFace(
      fill: group.ground.buttonColor(group.colors),
      radius: 100,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _tray(
        group,
        // The group's corners go with its buttons'.
        face.copyWith(radius: group.face(face).radius),
        expanded: expand,
        children: [
          for (final item in items)
            RawButton(
              onPressed: item.onPressed,
              semanticLabel: item.label,
              excludeSemantics: true,
              mouseCursor: HyperPart.cursor(
                layers,
                enabled: item.onPressed != null,
              ),
              builder: (context, states, _) {
                final part = HyperPart(context, layers, states);
                return _piece(
                  part,
                  HyperFace(
                    fill: part.colors.card.withValues(alpha: 0),
                    radius: 100,
                    lineGap: -2,
                  ),
                  label: item.label,
                  icon: item.icon,
                  iconOnly: iconsOnly,
                  ink: part.ink(part.colors.buttonInk),
                );
              },
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// Options that can each be on or off, such as bold, italic and underlined. For
/// one of several, use a [HyperSegmentedButton].
///
/// ```dart
/// HyperToggleGroup<Mark>(
///   semanticLabel: 'Marks',
///   options: const [
///     HyperSegment(value: Mark.bold, label: 'Bold'),
///     HyperSegment(value: Mark.italic, label: 'Italic'),
///   ],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Actions}
class HyperToggleGroup<T> extends StatelessWidget {
  /// A group of [options], of which [selected] are on.
  const HyperToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.iconsOnly = false,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The options.
  final List<HyperSegment<T>> options;

  /// The options that are on.
  final Set<T> selected;

  /// Called with the options that are on; null disables all of them.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on at once.
  final bool multiSelectionEnabled;

  /// Whether all can be off.
  final bool emptySelectionAllowed;

  /// Whether only the icons are shown, where an option has one.
  final bool iconsOnly;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.toggleGroupStyle]: the background, the
  /// text and the icons of the options, the space inside and the mouse cursor.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).toggleGroupStyle];
    final byValue = {for (final option in options) option.value: option};
    return RawSegmentedButton<T>(
      options: [for (final option in options) option.value],
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      multiSelectionEnabled: multiSelectionEnabled,
      emptySelectionAllowed: emptySelectionAllowed,
      isEnabled: (value) => byValue[value]!.enabled,
      labelOf: (value) =>
          byValue[value]!.semanticLabel ?? byValue[value]!.label,
      semanticLabel: semanticLabel,
      minimumSize: Size.zero,
      mouseCursor: HyperPart.cursor(
        layers,
        enabled: onSelectionChanged != null,
      ),
      layoutBuilder: (context, items) {
        final part = HyperPart(context, layers, const {});
        final c = part.colors;
        return _tray(
          part,
          HyperFace(
            fill: part.ground == HyperGroundKind.page ? c.card : c.cardOnSheet,
            material: HyperMaterial.card,
            radius: 100,
            edge: c.rule,
            edgeWidth: part.isStrong ? 1 : 0.5,
          ),
          expanded: expand,
          children: items,
        );
      },
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        final part = HyperPart(context, layers, states);
        final on = states.contains(WidgetState.selected);
        return _piece(
          part,
          HyperFace(
            fill: on
                ? part.colors.chosen
                : part.colors.card.withValues(alpha: 0),
            radius: 100,
            lineGap: -2,
          ),
          label: option.label,
          icon: option.icon,
          iconOnly: iconsOnly,
          ink: part.ink(on ? part.accent : part.colors.ink),
          hoverBy: hyperRowHover,
          // The accent on this grey is just strong enough to read: only a press
          // changes it.
          washes: !on || part.isPressed,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
