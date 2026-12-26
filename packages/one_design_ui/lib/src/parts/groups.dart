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
import 'segmented.dart';

// What a group's pieces lie in: one long [face].
Widget _tray(
  OnePart part,
  OneFace face, {
  required List<Widget> children,
  required bool expanded,
}) => OneSurface(
  feel: part.feel,
  face: face,
  child: Padding(
    // Over and under a piece the face's rim is part of it, so that a finger
    // finds it.
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: OnePillRow(
      index: -1,
      pill: (context, held) => const SizedBox.shrink(),
      equal: true,
      expand: expanded,
      stacks: true,
      children: children,
    ),
  ),
);

// One piece of a group: its words, its icon or both, on [face].
Widget _piece(
  OnePart part,
  OneFace face, {
  required String label,
  required Widget? icon,
  required bool iconOnly,
  required Color ink,
}) {
  final alone = iconOnly && icon != null;
  final words = Text(label, textAlign: TextAlign.center);
  return OnePressable(
    minSize: Size.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: part.surface(
        face,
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
              child: OneWords(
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

/// One button of an [OneButtonGroup].
///
/// {@category Actions}
@immutable
class OneButtonGroupItem {
  /// A button that reads [label] and does [onPressed].
  const OneButtonGroupItem({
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
/// Each acts at once. For a choice that stays take an [OneSegmentedButton]
/// or an [OneToggleGroup]. Where a row has no room for a whole word, the
/// buttons stand under each other.
///
/// ```dart
/// OneButtonGroup(
///   semanticLabel: 'Edit',
///   items: [
///     OneButtonGroupItem(label: 'Cut', onPressed: cut),
///     OneButtonGroupItem(label: 'Copy', onPressed: copy),
///     OneButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class OneButtonGroup extends StatelessWidget {
  /// A group of [items].
  const OneButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<OneButtonGroupItem> items;

  /// Whether an item with an icon shows that alone.
  final bool iconsOnly;

  /// Whether they share the whole width.
  final bool expanded;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [OneThemeData.buttonStyle]: the levers, the
  /// buttons' words and icons, and the padding.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).buttonStyle];
    final group = OnePart(context, layers, const {});
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _tray(
        group,
        OneFace(fill: group.ground.fillColor(group.colors), radius: 100),
        expanded: expanded,
        children: [
          for (final item in items)
            RawButton(
              onPressed: item.onPressed,
              semanticLabel: item.label,
              excludeSemantics: true,
              mouseCursor: OnePart.cursor(
                layers,
                enabled: item.onPressed != null,
              ),
              builder: (context, states, _) {
                final part = OnePart(context, layers, states);
                return _piece(
                  part,
                  OneFace(
                    fill: part.colors.card.withValues(alpha: 0),
                    radius: 100,
                    lineGap: -2,
                  ),
                  label: item.label,
                  icon: item.icon,
                  iconOnly: iconsOnly,
                  ink: part.ink(part.colors.ink),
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
      ..add(FlagProperty('expanded', value: expanded, ifTrue: 'expanded'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Choices that can each be on or off, in one row: bold, italic and underline.
/// What is on is in the accent on a grey pill.
///
/// For one choice of several take a [OneSegmentedButton], whose pill glides
/// from one to the next.
///
/// ```dart
/// OneToggleGroup<Mark>(
///   semanticLabel: 'Marks',
///   options: const [
///     OneSegment(value: Mark.bold, label: 'Bold'),
///     OneSegment(value: Mark.italic, label: 'Italic'),
///   ],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Actions}
class OneToggleGroup<T> extends StatelessWidget {
  /// A group of [options] with [selected] on.
  const OneToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The choices.
  final List<OneSegment<T>> options;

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
  final bool expanded;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [OneThemeData.toggleStyle]: the levers, the faces,
  /// words and icons of the options, and the padding.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).toggleStyle];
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
      mouseCursor: OnePart.cursor(layers, enabled: onSelectionChanged != null),
      layoutBuilder: (context, items) {
        final part = OnePart(context, layers, const {});
        final c = part.colors;
        return _tray(
          part,
          OneFace(
            fill: part.ground == OneGroundKind.page ? c.card : c.cardOnSheet,
            radius: 100,
            edge: c.rule,
            edgeWidth: part.isStrong ? 1 : 0.5,
          ),
          expanded: expanded,
          children: items,
        );
      },
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        final part = OnePart(context, layers, states);
        final on = states.contains(WidgetState.selected);
        return _piece(
          part,
          OneFace(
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
