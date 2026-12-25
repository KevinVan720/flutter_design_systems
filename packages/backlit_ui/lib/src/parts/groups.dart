import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'segmented.dart';
import 'panel_row.dart';

/// One button of a [BacklitButtonGroup].
///
/// {@category Actions}
@immutable
class BacklitButtonGroupItem {
  /// A button that reads [label] and does [onPressed].
  const BacklitButtonGroupItem({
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

/// Buttons that belong together, in one opening: cut, copy and paste.
///
/// Each acts at once. For a choice that stays take a [BacklitSegmentedButton]
/// or a [BacklitToggleGroup]. Where a row has no room for a whole word, the
/// buttons stand under each other.
///
/// ```dart
/// BacklitButtonGroup(
///   semanticLabel: 'Edit',
///   items: [
///     BacklitButtonGroupItem(label: 'Cut', onPressed: cut),
///     BacklitButtonGroupItem(label: 'Copy', onPressed: copy),
///     BacklitButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class BacklitButtonGroup extends StatelessWidget {
  /// A group of [items].
  const BacklitButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expanded = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<BacklitButtonGroupItem> items;

  /// Whether an item with an icon shows that alone.
  final bool iconsOnly;

  /// Whether they share the whole width.
  final bool expanded;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.buttonStyle]: the light, the buttons'
  /// faces, words and icons, and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).buttonStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: backlitPanelRow(
        BacklitPart(context, layers, const {}),
        expanded: expanded,
        children: [
          for (final item in items)
            RawButton(
              onPressed: item.onPressed,
              semanticLabel: item.label,
              excludeSemantics: true,
              mouseCursor: BacklitPart.cursor(
                layers,
                enabled: item.onPressed != null,
              ),
              builder: (context, states, _) {
                final part = BacklitPart(context, layers, states);
                return backlitRowPanel(
                  part,
                  BacklitFace(
                    fill: part.raised,
                    radius: part.height / 2 - 4,
                    gap: 5,
                    touch: 0.7,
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
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// Choices that can each be on or off, in one opening: bold, italic and
/// underline. What is on has a lamp behind it.
///
/// Without light, what is on has a brighter panel. For one choice of several
/// take a [BacklitSegmentedButton].
///
/// ```dart
/// BacklitToggleGroup<Mark>(
///   semanticLabel: 'Marks',
///   options: const [
///     BacklitSegment(value: Mark.bold, label: 'Bold'),
///     BacklitSegment(value: Mark.italic, label: 'Italic'),
///   ],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Actions}
class BacklitToggleGroup<T> extends StatelessWidget {
  /// A group of [options] with [selected] on.
  const BacklitToggleGroup({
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
  final List<BacklitSegment<T>> options;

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

  /// Its look over [BacklitThemeData.toggleStyle]: the light, the faces, words
  /// and icons of the options, and the padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).toggleStyle];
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
      mouseCursor: BacklitPart.cursor(
        layers,
        enabled: onSelectionChanged != null,
      ),
      layoutBuilder: (context, items) => backlitPanelRow(
        BacklitPart(context, layers, const {}),
        expanded: expanded,
        children: items,
      ),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        final part = BacklitPart(context, layers, states);
        final on = states.contains(WidgetState.selected);
        return backlitRowPanel(
          part,
          backlitToggleFace(part, on: on, radius: part.height / 2 - 4),
          label: option.label,
          icon: option.icon,
          iconOnly: iconsOnly,
          ink: part.ink(
            on || part.isOver ? part.colors.ink : part.colors.inkMuted,
          ),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
