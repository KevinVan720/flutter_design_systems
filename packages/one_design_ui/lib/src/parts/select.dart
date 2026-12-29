import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'kit.dart';
import 'opening.dart';
import 'text_field.dart' show OneFieldLine;

/// How a menu, a popover and a note at the foot of a page open. Not exported.
const RawMotion oneOpeningMotion = OneMotion.pop;

/// One choice of a [OneSelect].
///
/// {@category Inputs}
@immutable
class OneSelectItem<T> {
  /// The choice [value], shown as [label].
  const OneSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// What it stands for.
  final T value;

  /// Its words.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a menu of choices and holds one: its name, what is chosen
/// and a line under it.
///
/// ```dart
/// OneSelect<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       OneSelectItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class OneSelect<T extends Object> extends StatelessWidget {
  /// The choices [items], at [value].
  const OneSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  });

  /// The choices, in order.
  final List<OneSelectItem<T>> items;

  /// The one chosen; null for none yet.
  final T? value;

  /// Called with the choice made; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Its name, over it.
  final String? labelText;

  /// What stands in it while nothing is chosen.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether a choice has to be made.
  final bool required;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// The field's states, to read or to set.
  final WidgetStatesController? statesController;

  /// The field's look over [OneThemeData.selectStyle]: the feel, the
  /// box, the words, the arrows, the corner, the padding and the cursor.
  final OneStyle? style;

  /// The menu's look over [OneThemeData.menuStyle].
  final OneStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).selectStyle];
    final error =
        errorText ?? (RawInputDecorator.isErrorOf(context) ? '' : null);
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: labelText,
      displayStringForOption: _label,
      isOptionEnabled: (option) =>
          items.firstWhere((item) => item.value == option).enabled,
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      presentation: RawSelectPopover<T>(
        motion: oneOpeningMotion,
        consumeOutsideTaps: true,
        // The list opens over its field.
        placement: RawPopoverPlacement(
          gap: 4 - math.max(36, RawTapTargets.of(context).sizeOn().height),
        ),
        surfaceBuilder: (context, info, menu) => OneMenuPanel(
          info: info,
          style: menuStyle,
          child: menu.buildList(
            context,
            padding: const EdgeInsets.symmetric(vertical: 6),
          ),
        ),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticValue: field.label,
        isError: error != null,
        mouseCursor: OnePart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => oneChoiceField(
          context,
          layers,
          states,
          shown: field.label,
          hintText: hintText,
          isCovered: field.isOpen,
        ),
      ),
      optionBuilder: (context, option, states) => OneMenuRow(
        label: Text(_label(option)),
        states: states,
        chosen: option == value,
        style: menuStyle,
      ),
    );
    return oneField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: select,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// The piece a menu's rows stand on. Not exported.
class OneMenuPanel extends StatelessWidget {
  /// A piece that grows as [info] or [animation] says; it is simply there when
  /// both are null.
  const OneMenuPanel({
    super.key,
    this.info,
    this.animation,
    this.style,
    required this.child,
  });

  /// How open it is, and where it opened from.
  final RawPopoverInfo? info;

  /// How open a list at a line of text is.
  final Animation<double>? animation;

  /// Its look over [OneThemeData.menuStyle].
  final OneStyle? style;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).menuStyle,
    ], const {});
    final opened = info;
    return OneOpening(
      part: part,
      animation: opened?.animation ?? animation,
      from: opened == null
          ? AlignmentDirectional.topStart.resolve(part.direction)
          : oneGrowsFrom(opened, part.direction),
      face: OneFace(
        fill: part.colors.menu,
        radius: 24,
        smooth: OneFace.running,
        through: OneFace.barThrough,
        lift: OneLift.high,
      ),
      cuts: true,
      child: child,
    );
  }
}

/// A row of a menu and of every list that a field opens: in the accent with a
/// tick when it is the one chosen. The one that a press or Enter would take is
/// darker from side to side, and has the outline of focus in place of that once
/// the arrow keys have moved to it. Not exported.
class OneMenuRow extends StatelessWidget {
  /// A row in [states].
  const OneMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen = false,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.isFree = false,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether it is the one chosen.
  final bool chosen;

  /// An icon before the words.
  final Widget? leading;

  /// A key or an icon after them.
  final Widget? trailing;

  /// Whether it destroys something.
  final bool isDestructiveAction;

  /// Whether it stands free in a list on a page or a panel, not from side to side
  /// of a menu: its corners are round.
  final bool isFree;

  /// Its look over [OneThemeData.menuStyle].
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(
      context,
      [
        for (final layer in [style, OneTheme.of(context).menuStyle])
          oneItemStyle(layer),
      ],
      {...states, if (chosen) WidgetState.selected},
    );
    final c = part.colors;
    final ink = part.ink(
      isDestructiveAction
          ? c.danger
          : chosen
          ? part.accentInk
          : c.ink,
    );
    final type = part.theme.textTheme.body.copyWith(
      fontSize: leading == null ? 16.2 : 15.7,
      height: leading == null ? 21 / 16.2 : 20 / 15.7,
    );
    return OnePressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        OneFace(
          fill: c.menu.withValues(alpha: 0),
          radius: isFree || part.isFocused ? 16 : 0,
          // Within the round corners of the menu.
          lineGap: isFree ? oneInside : -5,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.height(leading == null ? 48.5 : 44.8),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: leading == null ? 24 : 21,
              vertical: 9,
            ),
            child: oneWords(
              Row(
                children: [
                  if (leading case final glyph?) ...[
                    glyph,
                    const SizedBox(width: 20),
                  ],
                  Expanded(child: label),
                  if (trailing case final end?) ...[
                    const SizedBox(width: 14),
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        color: part.isDisabled ? c.inkOff : c.inkMuted,
                      ),
                      child: end,
                    ),
                  ],
                  if (chosen) ...[
                    const SizedBox(width: 14),
                    OneIcon(
                      OneIcons.check,
                      size: 22,
                      weight: 2.1,
                      color: part.isDisabled ? ink : part.accent,
                    ),
                  ],
                ],
              ),
              style: part
                  .text(chosen ? oneWeight(type, 600) : type, ink)
                  .copyWith(color: ink),
              icon: part.look.iconColor ?? ink,
              iconSize: part.look.iconSize ?? 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of a [OneMenu]: an action, or a line between actions.
///
/// {@category Actions}
typedef OneMenuEntry = RawMenuEntry;

/// A menu of actions that opens from what [builder] draws.
///
/// ```dart
/// OneMenu(
///   entries: [
///     OneMenuEntry(label: 'Rename', onPressed: rename),
///     const OneMenuEntry.divider(),
///     OneMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => OneIconButton.plain(
///     icon: const OneIcon(OneIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class OneMenu extends StatelessWidget {
  /// A menu of [entries].
  const OneMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.align = RawPopoverAlign.end,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<OneMenuEntry> entries;

  /// The edge of what opens it that it lines up with: its end, where a page's
  /// menu button stands, or its start, under a row's words.
  final RawPopoverAlign align;

  /// Draws what opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Its look over [OneThemeData.menuStyle]: the feel, the piece, the
  /// words and the icons.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'A OneMenu opens no menu from a menu.',
    );
    // An icon on one row gives every row its room: the words line up.
    final icons = entries.any((entry) => entry.leading != null);
    return RawPopover(
      motion: oneOpeningMotion,
      // A touch beside it closes it and does nothing else.
      consumeOutsideTaps: true,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        gap: 6,
        margin: 12,
        // It opens where all of its rows have room, a long one of eight.
        preferredExtent:
            12 +
            math.min(entries.length, 8) *
                math.max(48.5, MediaQuery.textScalerOf(context).scale(24) + 20),
        align: align,
        matchAnchorWidth: false,
        maxWidth: 300,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => oneMenuList(info, [
        for (final entry in entries)
          if (entry.divider)
            const OneMenuLine()
          else
            _row(context, entry, info, icons: icons),
      ], style: style),
    );
  }

  Widget _row(
    BuildContext context,
    OneMenuEntry entry,
    RawPopoverInfo info, {
    required bool icons,
  }) {
    final run = entry.onPressed;
    return RawMenuRow(
      onPressed: run == null
          ? null
          : () {
              info.closeFor(RawOpenChangeReason.itemPress);
              run();
            },
      checked: entry.checked,
      semanticLabel: entry.label,
      builder: (context, states) =>
          oneMenuEntryRow(entry, states, icons: icons, style: style),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(EnumProperty('align', align, defaultValue: RawPopoverAlign.end))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// The row of [entry] in a menu; one with a menu of its own ends in an arrow.
/// With [icons] a row without an icon keeps its room, so that the words line
/// up. Not exported.
Widget oneMenuEntryRow(
  OneMenuEntry entry,
  Set<WidgetState> states, {
  required bool icons,
  OneStyle? style,
}) => OneMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked ?? false,
  leading: entry.leading ?? (icons ? const SizedBox(width: 22) : null),
  trailing: entry.isSubmenu
      ? const OneIcon(OneIcons.chevronEnd, size: 16)
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// The piece the rows of a menu stand on. Not exported.
Widget oneMenuList(RawPopoverInfo info, List<Widget> rows, {OneStyle? style}) =>
    OneMenuPanel(
      info: info,
      style: style,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 168,
          maxWidth: 300,
          maxHeight: info.maxSize.height,
        ),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
      ),
    );

/// A line between two groups of a menu's rows. Not exported.
class OneMenuLine extends StatelessWidget {
  /// The line.
  const OneMenuLine({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 7),
    child: OneDivider.dotted(indent: 11),
  );
}

/// The closed field of a select or a date: what is chosen, and [icon]. Its line
/// says what a pointer and the keyboard do to it, as any field's does, and that it
/// [isOpen]. While it [isCovered] by its list nothing of its words looks out at
/// the list's corners. Not exported.
Widget oneChoiceField(
  BuildContext context,
  List<OneStyle?> layers,
  Set<WidgetState> states, {
  required String? shown,
  required String? hintText,
  OneIconData icon = OneIcons.chevronDown,
  bool isOpen = false,
  bool isCovered = false,
}) {
  final shownStates = {
    ...states.difference(const {WidgetState.pressed, WidgetState.hovered}),
    if (isOpen) WidgetState.focused,
  };
  final part = OnePart(context, layers, shownStates);
  final c = part.colors;
  final least = part.look.minimumSize;
  // A style's line goes round it, in place of the one under it.
  final isBoxed = part.look.side != null || part.look.shadows != null;
  final own = OneFace(fill: c.wash.withValues(alpha: 0), radius: 8);
  return OnePressable(
    child: part.surface(
      isBoxed
          ? part.rimmedField(
              own,
              says: part.isError
                  ? c.danger
                  : part.isFocused
                  ? c.ink
                  : null,
              width: 2,
            )
          : own,
      rim: false,
      ring: false,
      child: OneFieldLine(
        isBoxed: isBoxed,
        line: part.look.sideColor,
        part: OnePart(context, [
          for (final layer in layers) oneItemStyle(layer),
        ], shownStates),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? oneFieldHeight(context, part),
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(vertical: 6, horizontal: part.fieldInset),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AnimatedOpacity(
                    opacity: isCovered ? 0 : 1,
                    alwaysIncludeSemantics: true,
                    duration: const Duration(milliseconds: 140),
                    child: Text(
                      shown ?? hintText ?? '',
                      // What is chosen is read whole.
                      maxLines: shown == null ? 1 : null,
                      overflow: shown == null ? TextOverflow.ellipsis : null,
                      style: part.text(
                        part.theme.textTheme.body,
                        part.ink(shown == null ? c.hint : c.ink),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OneIcon(
                  icon,
                  size: 20,
                  color: part.iconInk(c.inkMuted),
                  applyTextScaling: false,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
