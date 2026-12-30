import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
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
  face: part.rimmed(face),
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
        rim: false,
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

/// A button of a [OneButtonGroup].
///
/// {@category Actions}
@immutable
class OneButtonGroupItem {
  /// A button called [label].
  const OneButtonGroupItem({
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
/// each other where they don't fit. For a choice, use a [OneSegmentedButton] or
/// a [OneToggleGroup].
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
  /// A group with [items].
  const OneButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<OneButtonGroupItem> items;

  /// Whether only the icons are shown, where a button has one.
  final bool iconsOnly;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.buttonStyle]: the background, the text and
  /// the icons of the buttons, the space inside and the mouse cursor.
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
        expanded: expand,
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
                    lineGap: oneInside,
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
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Options that can each be on or off, such as bold, italic and underlined. For
/// one of several, use a [OneSegmentedButton].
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
  /// A group of [options], of which [selected] are on.
  const OneToggleGroup({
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
  final List<OneSegment<T>> options;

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

  /// Its style, over [OneThemeData.toggleGroupStyle]: the background, the text
  /// and the icons of the options, the space inside and the mouse cursor.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).toggleGroupStyle];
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
            fill: part.ground.isPage ? c.card : c.cardOnSheet,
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
        final part = OnePart(context, layers, states);
        final on = states.contains(WidgetState.selected);
        return _piece(
          part,
          OneFace(
            fill: on
                ? part.colors.chosen
                : part.colors.card.withValues(alpha: 0),
            radius: 100,
            lineGap: oneInside,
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
