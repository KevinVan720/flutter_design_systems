import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'segmented.dart';

/// A button of a [WeButtonGroup].
///
/// {@category Actions}
@immutable
class WeButtonGroupItem {
  /// A button with [label].
  const WeButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// The label. When only the icon is shown, it is the name for a screen
  /// reader.
  final String label;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;
}

/// Buttons that belong together in one grey box, such as to cut, copy and
/// paste.
///
/// For options that stay selected, use a [WeSegmentedButton] or a
/// [WeToggleGroup].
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

  /// Whether buttons with an icon show only the icon.
  final bool iconsOnly;

  /// Whether they share the whole width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.buttonStyle]. `sideColor` is for the lines
  /// between the buttons.
  ///
  /// Doesn't use `minimumSize`.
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

/// Options in one grey box that can each be on or off, such as bold and italic.
///
/// For one of several options, use a [WeSegmentedButton].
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
  /// A group of [options].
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

  /// The options, in order.
  final List<WeSegment<T>> options;

  /// The values that are on.
  final Set<T> selected;

  /// Called with all the values that are on after a press; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be on.
  final bool multiSelectionEnabled;

  /// Whether all of them can be off.
  final bool emptySelectionAllowed;

  /// Whether options with an icon show only the icon.
  final bool iconsOnly;

  /// Whether they share the whole width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.toggleGroupStyle]. `sideColor` is for the
  /// lines between the options. It can differ for [WidgetState.selected].
  ///
  /// Doesn't use `minimumSize`.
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
