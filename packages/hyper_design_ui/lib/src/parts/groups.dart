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

/// One button of a [HyperButtonGroup].
///
/// {@category Actions}
@immutable
class HyperButtonGroupItem {
  /// A button that reads [label] and does [onPressed].
  const HyperButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its words; a screen reader's where only the icon shows.
  final String label;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// An icon before the words, or in their place.
  final Widget? icon;
}

/// Buttons that belong together, on one long grey face: cut, copy and paste.
///
/// Each acts at once. For a choice that stays take a [HyperSegmentedButton]
/// or a [HyperToggleGroup]. Where a row has no room for a whole word, the
/// buttons stand under each other.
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
  /// A group of [items].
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

  /// Whether an item with an icon shows that alone.
  final bool iconsOnly;

  /// Whether they share the whole width.
  final bool expand;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.buttonStyle]: the feel, the
  /// buttons' words and icons, and the padding.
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

/// Choices that can each be on or off, in one row: bold, italic and underline.
/// What is on is in the accent on a grey pill.
///
/// For one choice of several take a [HyperSegmentedButton], whose pill glides
/// from one to the next.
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
  /// A group of [options] with [selected] on.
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

  /// The choices.
  final List<HyperSegment<T>> options;

  /// What is on.
  final Set<T> selected;

  /// Called with what is on after a press; null turns the group off.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether more than one can be on.
  final bool multiSelectionEnabled;

  /// Whether none can be on.
  final bool emptySelectionAllowed;

  /// Whether an option with an icon shows that alone.
  final bool iconsOnly;

  /// Whether they share the whole width.
  final bool expand;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.toggleGroupStyle]: the feel, the faces,
  /// words and icons of the options, and the padding.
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
