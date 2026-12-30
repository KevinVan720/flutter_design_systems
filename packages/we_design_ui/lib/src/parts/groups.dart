import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'segmented.dart';

/// One button of a [WeButtonGroup].
///
/// {@category Actions}
@immutable
class WeButtonGroupItem {
  /// A button that reads [label] and does [onPressed].
  const WeButtonGroupItem({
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

/// Buttons that belong together, on one grey block: cut, copy and paste.
///
/// Each acts at once. For a choice that stays take a [WeSegmentedButton]
/// or a [WeToggleGroup]. Where a row has no room for a whole word, the
/// buttons stand under each other.
///
/// ```dart
/// WeButtonGroup(
///   semanticLabel: 'Edit',
///   items: [
///     WeButtonGroupItem(label: 'Cut', onPressed: cut),
///     WeButtonGroupItem(label: 'Copy', onPressed: copy),
///     WeButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class WeButtonGroup extends StatelessWidget {
  /// A group of [items].
  const WeButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<WeButtonGroupItem> items;

  /// Whether an item with an icon shows that alone.
  final bool iconsOnly;

  /// Whether they share the whole width.
  final bool expand;

  /// The group's name for a screen reader.
  final String? semanticLabel;

  /// Its look over [WeThemeData.buttonStyle]: the ground, the lines, the words,
  /// the icons and the padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).buttonStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: weTray(
        context,
        WePart(context, layers, const {}),
        expanded: expand,
        iconsOnly: iconsOnly,
        children: [
          for (final item in items)
            RawButton(
              onPressed: item.onPressed,
              semanticLabel: item.label,
              excludeSemantics: true,
              mouseCursor: WePart.cursor(
                layers,
                enabled: item.onPressed != null,
              ),
              builder: (context, states, _) => weTrayPiece(
                WePart(context, layers, states),
                on: false,
                expanded: expand,
                label: item.label,
                icon: item.icon,
                iconOnly: iconsOnly,
                acts: true,
              ),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// Choices that can each be on or off, on one grey block: bold, italic and
/// underline. What is on is a darker grey.
///
/// For one choice of several take a [WeSegmentedButton].
///
/// ```dart
/// WeToggleGroup<Mark>(
///   semanticLabel: 'Marks',
///   options: const [
///     WeSegment(value: Mark.bold, label: 'Bold'),
///     WeSegment(value: Mark.italic, label: 'Italic'),
///   ],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Actions}
class WeToggleGroup<T> extends StatelessWidget {
  /// A group of [options] with [selected] on.
  const WeToggleGroup({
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
  final List<WeSegment<T>> options;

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

  /// Its look over [WeThemeData.toggleGroupStyle]: the grounds, the lines, the
  /// words, the icons and the padding.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).toggleGroupStyle];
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
      mouseCursor: WePart.cursor(layers, enabled: onSelectionChanged != null),
      layoutBuilder: (context, items) => weTray(
        context,
        WePart(context, layers, const {}),
        expanded: expand,
        iconsOnly: iconsOnly,
        children: items,
      ),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        return weTrayPiece(
          WePart(context, layers, states),
          on: states.contains(WidgetState.selected),
          expanded: expand,
          label: option.label,
          icon: option.icon,
          iconOnly: iconsOnly,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
