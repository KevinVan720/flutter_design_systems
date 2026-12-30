import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'lamp_row.dart';
import 'segmented.dart';

// The grey tray a group's pieces lie in; not [shown], they only stand together.
Widget _tray(
  AuroraPart part, {
  required List<Widget> children,
  required bool expanded,
  bool shown = true,
}) => AuroraSurface(
  effects: part.effects,
  face: part.rimmed(
    AuroraFace(
      fill: part.colors.tray,
      hairline: 0.07,
      opacity: shown ? 1 : 0,
      radius: part.height / 2,
      reach: 0,
    ),
  ),
  child: Padding(
    // Over and under a piece the tray's rim is part of it, so that a finger
    // finds it.
    padding: const EdgeInsets.symmetric(horizontal: 3),
    child: AuroraLampRow(
      index: -1,
      lamp: const SizedBox.shrink(),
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
  AuroraPart part,
  AuroraFace face, {
  required String label,
  required Widget? icon,
  required bool iconOnly,
  required Color ink,
}) {
  final alone = iconOnly && icon != null;
  final words = Text(label, textAlign: TextAlign.center);
  return AuroraPressable(
    minSize: Size.zero,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: part.surface(
        face,
        rim: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.height - 6,
            minWidth: part.height - 2,
          ),
          child: Padding(
            padding: alone
                ? EdgeInsets.zero
                : part.padding(const EdgeInsets.symmetric(horizontal: 15)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AuroraWords(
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

/// A button of an [AuroraButtonGroup].
///
/// {@category Actions}
@immutable
class AuroraButtonGroupItem {
  /// A button called [label].
  const AuroraButtonGroupItem({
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
/// each other where they don't fit.
///
/// For a choice, use an [AuroraSegmentedButton] or an [AuroraToggleGroup].
///
/// ```dart
/// AuroraButtonGroup(
///   semanticLabel: 'Edit',
///   items: [
///     AuroraButtonGroupItem(label: 'Cut', onPressed: cut),
///     AuroraButtonGroupItem(label: 'Copy', onPressed: copy),
///     AuroraButtonGroupItem(label: 'Paste', onPressed: paste),
///   ],
/// )
/// ```
///
/// {@category Actions}
class AuroraButtonGroup extends StatelessWidget {
  /// A group with [items].
  const AuroraButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.expand = false,
    this.semanticLabel,
    this.style,
  });

  /// The buttons.
  final List<AuroraButtonGroupItem> items;

  /// Whether only the icons are shown, where a button has one.
  final bool iconsOnly;

  /// Whether they fill the width.
  final bool expand;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.buttonStyle]: the light, the background,
  /// the text and the icons of the buttons, the space inside and the mouse
  /// cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).buttonStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: _tray(
        AuroraPart(context, layers, const {}),
        // White on a grey tray is what a chosen segment looks like.
        shown: AuroraTheme.of(context).colors.isDark,
        expanded: expand,
        children: [
          for (final item in items)
            RawButton(
              onPressed: item.onPressed,
              semanticLabel: item.label,
              excludeSemantics: true,
              mouseCursor: AuroraPart.cursor(
                layers,
                enabled: item.onPressed != null,
              ),
              builder: (context, states, _) {
                final part = AuroraPart(context, layers, states);
                return _piece(
                  part,
                  AuroraFace(
                    fill: auroraRaised(part),
                    hairline: auroraRaisedEdge(part),
                    radius: part.height / 2 - 3,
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
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expanded'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// Options that can each be on or off, such as bold, italic and underlined. For
/// one of several, use an [AuroraSegmentedButton].
///
/// ```dart
/// AuroraToggleGroup<Mark>(
///   semanticLabel: 'Marks',
///   options: const [
///     AuroraSegment(value: Mark.bold, label: 'Bold'),
///     AuroraSegment(value: Mark.italic, label: 'Italic'),
///   ],
///   selected: marks,
///   onSelectionChanged: (next) => setState(() => marks = next),
/// )
/// ```
///
/// {@category Actions}
class AuroraToggleGroup<T> extends StatelessWidget {
  /// A group of [options], of which [selected] are on.
  const AuroraToggleGroup({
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
  final List<AuroraSegment<T>> options;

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

  /// Its style, over [AuroraThemeData.toggleGroupStyle]: the light, the
  /// background, the text and the icons of the options, the space inside and
  /// the mouse cursor.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).toggleGroupStyle];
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
      mouseCursor: AuroraPart.cursor(
        layers,
        enabled: onSelectionChanged != null,
      ),
      layoutBuilder: (context, items) => _tray(
        AuroraPart(context, layers, const {}),
        expanded: expand,
        children: items,
      ),
      itemBuilder: (context, value, states) {
        final option = byValue[value]!;
        final part = AuroraPart(context, layers, states);
        final on = states.contains(WidgetState.selected);
        return _piece(
          part,
          auroraToggleFace(part, on: on, radius: part.height / 2 - 3),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The surface of an option in a group.
AuroraFace auroraToggleFace(
  AuroraPart part, {
  required bool on,
  required double radius,
}) {
  final c = part.colors;
  if (!on) {
    return AuroraFace(
      fill: part.isPlain && part.isPressed ? c.chosen : part.raisedOver,
      radius: radius,
      opacity: part.isOver ? 1 : 0,
    );
  }
  if (part.isPlain) {
    return AuroraFace(
      fill: c.isDark ? (part.isOver ? c.chosenOver : c.chosen) : c.raised,
      hairline: c.isDark ? 0.055 : 0.5,
      radius: radius,
    );
  }
  return AuroraFace(
    fill: part.isOver ? part.raisedOver : c.raised,
    radius: radius,
    flare: const AuroraFlare(strength: 0.62, width: 0.62, height: 14),
  );
}
