import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'glide_row.dart';
import 'ground.dart';
import 'segmented.dart';

// The pill a group's pieces lie in.
Widget _tray(
  BuildContext context,
  NothingPart part, {
  required List<Widget> children,
  required bool expanded,
}) => NothingSurface(
  face: part.rimmed(
    NothingFace(
      fill: NothingGround.isCard(context) ? part.colors.disc : part.colors.card,
      radius: part.corners.control,
    ),
  ),
  child: Padding(
    // Over and under a piece the pill's rim is part of it, so that a finger
    // finds it.
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: NothingGlideRow(
      index: -1,
      piece: const SizedBox.shrink(),
      equal: true,
      expand: expanded,
      stacks: true,
      gap: 2,
      children: children,
    ),
  ),
);

// One piece of a group: its words, its icon or both, on [face].
Widget _piece(
  NothingPart part,
  NothingFace face, {
  required String label,
  required Widget? icon,
  required bool iconOnly,
  required Color Function(NothingPart part, bool on) ink,
  bool on = false,
}) {
  final alone = iconOnly && icon != null;
  final words = Text(label, textAlign: TextAlign.center);
  return NothingPressable(
    minSize: Size.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: part.surface(
        face,
        rim: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.bankHeight - 4,
            minWidth: part.height,
          ),
          child: Padding(
            padding: alone
                ? EdgeInsets.zero
                : part.padding(const EdgeInsets.symmetric(horizontal: 14)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: NothingTurn(
                part: part,
                on: on,
                builder: (context, part, on) => NothingWords(
                  turnsAtOnce: part.isTurning,
                  style: part.text(part.type.label, ink(part, on)),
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
                              const SizedBox(width: 7),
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
    ),
  );
}

/// A button of a [NothingButtonGroup].
///
/// {@category Actions}
@immutable
class NothingButtonGroupItem {
  /// A button called [label].
  const NothingButtonGroupItem({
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
/// each other where they don't fit. For a choice, use a
/// [NothingSegmentedButton] or a [NothingToggleGroup].
///
/// ```dart
/// NothingButtonGroup(
///   semanticLabel: 'Edit',
///   items: [
///     NothingButtonGroupItem(label: 'Cut', onPressed: cut),
///     NothingButtonGroupItem(label: 'Copy', onPressed: copy),
///     NothingButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class NothingButtonGroup extends StatelessWidget {
  /// A group with [items].
  const NothingButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<NothingButtonGroupItem> items;

  /// Whether only the icons are shown, where a button has one.
  final bool iconsOnly;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.buttonStyle]: the background, the text
  /// and the icons of the buttons, the space inside and the mouse cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).buttonStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: NothingTight(
        child: _tray(
          context,
          NothingPart(context, layers, const {}),
          expanded: expand,
          children: [
            for (final item in items)
              RawButton(
                onPressed: item.onPressed,
                semanticLabel: item.label,
                excludeSemantics: true,
                mouseCursor: NothingPart.cursor(
                  layers,
                  enabled: item.onPressed != null,
                ),
                builder: (context, states, _) {
                  final part = NothingPart(context, layers, states);
                  return _piece(
                    part,
                    NothingFace(fill: part.veil, radius: part.corners.control),
                    label: item.label,
                    icon: item.icon,
                    iconOnly: iconsOnly,
                    ink: (part, _) => part.ink(part.colors.ink),
                  );
                },
              ),
          ],
        ),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// Options that can each be on or off, such as bold, italic and underlined. For
/// one of several, use a [NothingSegmentedButton].
///
/// ```dart
/// NothingToggleGroup<Mark>(
///   semanticLabel: 'Marks',
///   options: const [
///     NothingSegment(value: Mark.bold, label: 'Bold'),
///     NothingSegment(value: Mark.italic, label: 'Italic'),
///   ],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Actions}
class NothingToggleGroup<T> extends StatelessWidget {
  /// A group of [options], of which [selected] are on.
  const NothingToggleGroup({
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
  final List<NothingSegment<T>> options;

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

  /// Its style, over [NothingThemeData.toggleGroupStyle]: the background, the
  /// text and the icons of the options, the space inside, the height
  /// ([NothingStyle.minimumSize]) and the mouse cursor.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).toggleGroupStyle];
    final byValue = {for (final option in options) option.value: option};
    return NothingTight(
      child: RawSegmentedButton<T>(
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
        mouseCursor: NothingPart.cursor(
          layers,
          enabled: onSelectionChanged != null,
        ),
        layoutBuilder: (context, items) => _tray(
          context,
          NothingPart(context, layers, const {}),
          expanded: expand,
          children: items,
        ),
        itemBuilder: (context, value, states) {
          final option = byValue[value]!;
          final part = NothingPart(context, layers, states);
          final on = states.contains(WidgetState.selected);
          return _piece(
            part,
            nothingToggleFace(part, on: on),
            label: option.label,
            icon: option.icon,
            iconOnly: iconsOnly,
            on: on,
            ink: (part, on) => part.ink(
              on
                  ? part.colors.onMain
                  : part.isOver
                  ? part.colors.ink
                  : part.quietInk,
              solid: on,
            ),
          );
        },
      ),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The surface of an option in a [NothingToggleGroup].
NothingFace nothingToggleFace(NothingPart part, {required bool on}) =>
    NothingFace(
      fill: on ? part.overSolid(part.colors.main) : part.veil,
      radius: part.corners.control,
    );
