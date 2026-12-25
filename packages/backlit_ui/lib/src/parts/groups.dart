import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lamp_row.dart';
import 'segmented.dart';

// The opening a group's panels lie in.
Widget _opening(
  BacklitPart part, {
  required List<Widget> children,
  required bool expanded,
}) => BacklitSurface(
  isWall: true,
  effects: part.effects,
  face: BacklitFace.opening(
    fill: part.colors.open,
    radius: part.height / 2,
    touch: 0,
  ),
  child: Padding(
    // Over and under a panel the rim is part of it, so that a finger finds
    // it.
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: BacklitLampRow(
      index: -1,
      lamp: const SizedBox.shrink(),
      equal: true,
      expand: expanded,
      stacks: true,
      gap: 4,
      children: children,
    ),
  ),
);

// One panel of a group: its words, its icon or both, on [face].
Widget _piece(
  BacklitPart part,
  BacklitFace face, {
  required String label,
  required Widget? icon,
  required bool iconOnly,
  required Color ink,
}) {
  final alone = iconOnly && icon != null;
  final words = Text(label, textAlign: TextAlign.center);
  return BacklitPressable(
    minSize: Size.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: part.surface(
        face,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.height - 8,
            minWidth: part.height,
          ),
          child: Padding(
            padding: alone
                ? EdgeInsets.zero
                : part.padding(const EdgeInsets.symmetric(horizontal: 18)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: BacklitWords(
                style: part.text(part.theme.textTheme.label, ink),
                textAlign: TextAlign.center,
                child: IconTheme.merge(
                  data: IconThemeData(size: part.look.iconSize ?? 17),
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
  );
}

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
      child: _opening(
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
                return _piece(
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
/// take a [BacklitSegmentedButton], whose light glides from one to the next.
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
      layoutBuilder: (context, items) => _opening(
        BacklitPart(context, layers, const {}),
        expanded: expanded,
        children: items,
      ),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        final part = BacklitPart(context, layers, states);
        final on = states.contains(WidgetState.selected);
        return _piece(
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

/// The face of a choice that lies in an opening: nothing at rest, a panel
/// under a pointer, with a lamp behind it while it is on.
BacklitFace backlitToggleFace(
  BacklitPart part, {
  required bool on,
  required double radius,
}) {
  final c = part.colors;
  if (!on) {
    return BacklitFace(
      fill: part.raised,
      radius: radius,
      gap: 5,
      touch: 0.7,
      opacity: part.isOver ? 1 : 0,
    );
  }
  return BacklitFace(
    fill: part.raised,
    radius: radius,
    gap: 6,
    lamp: part.isPlain ? null : const BacklitLamp(power: 0.2, gap: 6),
    edge: part.isPlain ? c.ink : null,
  );
}
