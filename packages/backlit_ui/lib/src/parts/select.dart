import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'float.dart';
import 'text_field.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// How a menu, a dialog or a toast opens: quickly, and goes quicker.
const RawMotion backlitOpeningMotion = RawMotion.timed(
  duration: Duration(milliseconds: 190),
  reverseDuration: Duration(milliseconds: 120),
  curve: Curves.easeOut,
  reverseCurve: Curves.easeIn,
);

/// The lamp behind a menu.
const BacklitLamp backlitMenuLamp = BacklitLamp(power: 0.24, gap: 22);

/// The lamp behind a panel that comes beside another one, or by itself.
const BacklitLamp backlitQuietLamp = BacklitLamp(power: 0.16, gap: 16);

/// The lamp of a large panel over a dimmed page (a dialog, a sheet), [gap]
/// from it: on the dark wall weaker, so that the button on it stays the
/// brightest. Not exported.
BacklitLamp backlitPanelLamp(BacklitPart part, {required double gap}) =>
    BacklitLamp(power: part.colors.isDark ? 0.15 : 0.24, gap: gap);

/// The line round a piece that floats over the page without light.
Color backlitPlainEdge(BacklitPart part) =>
    part.colors.ink.withValues(alpha: 0.4);

/// One choice of a [BacklitSelect].
///
/// {@category Inputs}
@immutable
class BacklitSelectItem<T> {
  /// The choice [value], shown as [label].
  const BacklitSelectItem({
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

/// A field that opens a menu of choices and holds one.
///
/// ```dart
/// BacklitSelect<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       BacklitSelectItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class BacklitSelect<T extends Object> extends StatelessWidget {
  /// The choices [items], at [value].
  const BacklitSelect({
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
  final List<BacklitSelectItem<T>> items;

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

  /// The field's look over [BacklitThemeData.selectStyle]: the light, the
  /// opening, the words, the chevron, the corner, the padding and the cursor.
  final BacklitStyle? style;

  /// The menu's look over [BacklitThemeData.menuStyle].
  final BacklitStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).selectStyle];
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
      presentation: RawSelectPopover<T>(
        motion: backlitOpeningMotion,
        placement: const RawPopoverPlacement(gap: 12),
        surfaceBuilder: (context, info, menu) => BacklitMenuPanel(
          animation: info.animation,
          style: menuStyle,
          child: menu.buildList(context, padding: const EdgeInsets.all(7)),
        ),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticValue: field.label,
        isError: error != null,
        mouseCursor: BacklitPart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => backlitChoiceField(
          context,
          layers,
          states,
          shown: field.label,
          hintText: hintText,
        ),
      ),
      optionBuilder: (context, option, states) => BacklitMenuRow(
        label: Text(_label(option)),
        states: states,
        chosen: option == value,
        style: menuStyle,
      ),
    );
    return backlitField(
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
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// The panel a menu stands on, with a lamp behind it.
class BacklitMenuPanel extends StatelessWidget {
  /// A panel that opens with [animation].
  const BacklitMenuPanel({
    super.key,
    this.animation,
    this.lit = true,
    this.style,
    required this.child,
  });

  /// How open it is.
  final Animation<double>? animation;

  /// Whether its lamp is a menu's; quieter when it isn't.
  final bool lit;

  /// Its look over [BacklitThemeData.menuStyle].
  final BacklitStyle? style;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).menuStyle,
    ], const {});
    return BacklitFloat(
      part: part,
      animation: animation,
      face: BacklitFace(
        fill: part.colors.panel,
        radius: 20,
        touch: 0,
        lamp: part.isPlain ? null : (lit ? backlitMenuLamp : backlitQuietLamp),
        edge: part.isPlain ? backlitPlainEdge(part) : null,
      ),
      child: child,
    );
  }
}

/// A row of a menu: a raised panel under the pointer or the keyboard, a tick on
/// the one chosen.
class BacklitMenuRow extends StatelessWidget {
  /// A row in [states].
  const BacklitMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen = false,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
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

  /// Its look over [BacklitThemeData.menuStyle].
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).menuStyle],
      {...states, if (chosen) WidgetState.selected},
    );
    final c = part.colors;
    final ink = part.ink(isDestructiveAction ? part.danger : c.ink);
    final here = (part.isOver || part.isFocused) && !part.isDisabled;
    return BacklitPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        BacklitFace(
          fill: part.isPlain && part.isPressed ? part.raised : c.raised,
          radius: 14,
          gap: 5,
          touch: 0.7,
          opacity: here ? 1 : 0,
          line: part.isFocused ? 1 : 0,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height),
          child: Padding(
            padding: part.padding(
              const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            ),
            child: backlitWords(
              Row(
                children: [
                  if (leading case final glyph?) ...[
                    glyph,
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: label),
                  if (trailing case final end?) ...[
                    const SizedBox(width: 20),
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        color: part.isDisabled ? c.inkOff : c.inkMuted,
                      ),
                      child: end,
                    ),
                  ],
                  if (chosen) ...[
                    const SizedBox(width: 20),
                    const BacklitIcon(BacklitIcons.check, size: 17, weight: 2),
                  ],
                ],
              ),
              style: part.text(part.theme.textTheme.body, ink),
              icon: part.iconInk(
                isDestructiveAction ? part.danger : c.inkMuted,
              ),
              iconSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of a [BacklitMenu]: an action, or a line between actions.
///
/// {@category Actions}
typedef BacklitMenuEntry = RawMenuEntry;

/// A menu of actions that opens from what [builder] draws.
///
/// ```dart
/// BacklitMenu(
///   entries: [
///     BacklitMenuEntry(label: 'Rename', onPressed: rename),
///     const BacklitMenuEntry.divider(),
///     BacklitMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => BacklitIconButton.plain(
///     icon: const BacklitIcon(BacklitIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class BacklitMenu extends StatelessWidget {
  /// A menu of [entries].
  const BacklitMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// The rows, in order.
  final List<BacklitMenuEntry> entries;

  /// Draws what opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// How it lines up with what opens it: with its start, its middle or its end.
  final RawPopoverAlign align;

  /// Its look over [BacklitThemeData.menuStyle]: the light, the panel, the
  /// words and the icons.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'A BacklitMenu opens no menu from a menu.',
    );
    // An icon on one row gives every row its room: the words line up.
    final icons = entries.any((entry) => entry.leading != null);
    return RawPopover(
      motion: backlitOpeningMotion,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: align,
        // Room for its light under the button.
        gap: 12,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => backlitMenuList(info, [
        for (final entry in entries)
          if (entry.divider)
            const BacklitMenuLine()
          else
            _row(context, entry, info, icons: icons),
      ], style: style),
    );
  }

  Widget _row(
    BuildContext context,
    BacklitMenuEntry entry,
    RawPopoverInfo info, {
    required bool icons,
  }) {
    final run = entry.onPressed;
    return RawButton(
      onPressed: run == null
          ? null
          : () {
              info.closeFor(RawOpenChangeReason.itemPress);
              run();
            },
      checked: entry.checked,
      semanticLabel: entry.label,
      excludeSemantics: true,
      builder: (context, states, _) =>
          backlitMenuEntryRow(entry, states, icons: icons, style: style),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// The row of [entry] in a menu; one with a menu of its own ends in an arrow.
/// With [icons] a row without an icon keeps its room, so that the words line
/// up. Not exported.
Widget backlitMenuEntryRow(
  BacklitMenuEntry entry,
  Set<WidgetState> states, {
  required bool icons,
  BacklitStyle? style,
}) => BacklitMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked ?? false,
  leading: entry.leading ?? (icons ? const SizedBox(width: 18) : null),
  trailing: entry.isSubmenu
      ? const BacklitIcon(BacklitIcons.chevronEnd, size: 16)
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// The panel the rows of a menu stand on. Not exported.
Widget backlitMenuList(
  RawPopoverInfo info,
  List<Widget> rows, {
  BacklitStyle? style,
  bool lit = true,
}) => BacklitMenuPanel(
  animation: info.animation,
  lit: lit,
  style: style,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 200,
      maxWidth: 320,
      maxHeight: info.maxSize.height,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(7),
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
class BacklitMenuLine extends StatelessWidget {
  /// The line.
  const BacklitMenuLine({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
    child: SizedBox(
      height: 1,
      child: ColoredBox(color: BacklitTheme.of(context).colors.rule),
    ),
  );
}

/// The closed field of a select or a date: what is chosen, and [icon]. Not
/// exported.
Widget backlitChoiceField(
  BuildContext context,
  List<BacklitStyle?> layers,
  Set<WidgetState> states, {
  required String? shown,
  required String? hintText,
  BacklitIconData icon = BacklitIcons.chevronDown,
}) {
  final part = BacklitPart(context, layers, states);
  final c = part.colors;
  final least = part.look.minimumSize;
  return BacklitPressable(
    child: BacklitSurface(
      states: part.states,
      effects: part.effects,
      face: backlitWellFace(part),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? backlitFieldHeight,
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsetsDirectional.fromSTEB(16, 12, 14, 12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  shown ?? hintText ?? '',
                  // What is chosen is read whole.
                  maxLines: shown == null ? 1 : null,
                  overflow: shown == null ? TextOverflow.ellipsis : null,
                  style: part.text(
                    part.theme.textTheme.body,
                    part.ink(shown == null ? c.inkFaint : c.ink),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              BacklitIcon(icon, size: 18, color: part.iconInk(c.inkMuted)),
            ],
          ),
        ),
      ),
    ),
  );
}
