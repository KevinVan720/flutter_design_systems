import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'opening.dart';
import 'text_field.dart';

/// One choice of a [NothingSelect].
///
/// {@category Inputs}
@immutable
class NothingSelectItem<T> {
  /// The choice [value], shown as [label].
  const NothingSelectItem({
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
/// [NothingSelect.pill] is a button instead of a field, for a choice over a
/// list: what it shows, how it is sorted. Its menu is as wide as its longest
/// choice; a field's is as wide as the field.
///
/// ```dart
/// NothingSelect<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       NothingSelectItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class NothingSelect<T extends Object> extends StatelessWidget {
  /// The choices [items], at [value].
  const NothingSelect({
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
  }) : semanticLabel = null,
       _pill = false;

  /// A round button that shows [value] and opens the choices.
  ///
  /// ```dart
  /// NothingSelect<Shown>.pill(
  ///   semanticLabel: 'Show',
  ///   items: const [
  ///     NothingSelectItem(value: Shown.all, label: 'All tasks'),
  ///     NothingSelectItem(value: Shown.mine, label: 'My tasks'),
  ///   ],
  ///   value: shown,
  ///   onChanged: (next) => setState(() => shown = next),
  /// )
  /// ```
  const NothingSelect.pill({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.hintText,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  }) : labelText = null,
       helperText = null,
       errorText = null,
       required = false,
       _pill = true;

  final bool _pill;

  /// The choices, in order.
  final List<NothingSelectItem<T>> items;

  /// The one chosen; null for none yet.
  final T? value;

  /// Called with the choice made; null turns it off.
  final ValueChanged<T>? onChanged;

  /// Its name, over it.
  final String? labelText;

  /// What a screen reader calls a [NothingSelect.pill].
  final String? semanticLabel;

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

  /// The field's look over [NothingThemeData.selectStyle]: the box,
  /// its edge, the words, the chevron, the corner, the padding and the cursor.
  final NothingStyle? style;

  /// The menu's look over [NothingThemeData.menuStyle].
  final NothingStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).selectStyle];
    final error =
        errorText ?? (RawInputDecorator.isErrorOf(context) ? '' : null);
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: labelText ?? semanticLabel,
      displayStringForOption: _label,
      isOptionEnabled: (option) =>
          items.firstWhere((item) => item.value == option).enabled,
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      presentation: RawSelectPopover<T>(
        motion: nothingOpeningMotion,
        placement: RawPopoverPlacement(
          gap: _pill ? 4 : 8,
          matchAnchorWidth: !_pill,
        ),
        surfaceBuilder: (context, info, menu) {
          final list = menu.buildList(
            context,
            padding: _pill
                ? const EdgeInsets.all(8)
                : const EdgeInsets.symmetric(vertical: 6),
          );
          final panel = NothingMenuPanel(
            animation: info.animation,
            alignment: _pill
                ? info.side == RawPopoverSide.above
                      ? AlignmentDirectional.bottomStart
                      : AlignmentDirectional.topStart
                : nothingOpensFrom(info),
            isFilter: _pill,
            style: menuStyle,
            child: _pill
                ? ConstrainedBox(
                    constraints: BoxConstraints.loose(info.maxSize),
                    child: IntrinsicWidth(child: list),
                  )
                : list,
          );
          return _pill
              ? panel
              : NothingClearOfWords(side: info.side, child: panel);
        },
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        // A field's name is over it; a pill brings its own.
        semanticLabel: _pill ? semanticLabel : null,
        semanticValue: field.label,
        excludeSemantics: _pill && semanticLabel != null,
        isError: error != null,
        mouseCursor: NothingPart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => _pill
            ? _button(
                context,
                NothingPart(context, layers, states),
                field.label ?? hintText ?? '',
                isOpen: field.isOpen,
              )
            : nothingChoiceField(
                context,
                layers,
                states,
                shown: field.label,
                hintText: hintText,
                isOpen: field.isOpen,
              ),
      ),
      optionBuilder: (context, option, states) => _pill
          ? NothingChoiceRow(
              label: Text(_label(option)),
              states: states,
              chosen: option == value,
              small: true,
              style: menuStyle,
            )
          : NothingMenuRow(
              label: Text(_label(option)),
              states: states,
              // While nothing is chosen the words need no room for a tick.
              chosen: value == null ? null : option == value,
              style: menuStyle,
            ),
    );
    if (_pill) return select;
    return nothingField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: select,
    );
  }

  Widget _button(
    BuildContext context,
    NothingPart part,
    String shown, {
    required bool isOpen,
  }) {
    final c = part.colors;
    final least = part.look.minimumSize;
    return NothingPressable(
      child: part.surface(
        NothingFace(fill: part.overSolid(c.disc), radius: part.corners.control),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? (part.isCompact ? 36 : 48),
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsetsDirectional.only(
                start: part.isCompact ? 16 : 22,
                end: part.isCompact ? 12 : 21,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    shown,
                    style: part.text(
                      part.type.secondary.copyWith(color: c.ink),
                      part.ink(c.ink),
                    ),
                  ),
                ),
                SizedBox(width: part.isCompact ? 8 : 12),
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0,
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  curve: nothingEase,
                  child: NothingIcon(
                    NothingIcons.chevronDown,
                    size: 20,
                    weight: 2.2,
                    color: part.iconInk(c.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The piece a menu stands on, with its shadow.
class NothingMenuPanel extends StatelessWidget {
  /// A panel that opens with [animation].
  const NothingMenuPanel({
    super.key,
    this.animation,
    this.alignment = Alignment.topCenter,
    this.isFilter = false,
    this.style,
    required this.child,
  });

  /// How open it is.
  final Animation<double>? animation;

  /// The side toward what opened it, which keeps its place as it grows.
  final AlignmentGeometry alignment;

  /// Whether it is the short list of a [NothingSelect.pill]: in the light it is
  /// as grey as the page.
  final bool isFilter;

  /// Its look over [NothingThemeData.menuStyle].
  final NothingStyle? style;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) => NothingOverPage(builder: _panel);

  Widget _panel(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).menuStyle,
    ], const {});
    return NothingOpening(
      part: part,
      animation: animation,
      alignment: alignment,
      face: NothingFace(
        fill: isFilter && !part.colors.isDark
            ? part.colors.page
            : part.colors.menu,
        line: part.openEdge,
        radius: part.corners.menu,
        lift: 6,
      ),
      child: child,
    );
  }
}

/// A row of a menu and of every list that a field opens: a tick stands on the
/// one chosen, and the one that a press or Return would take is a pale pill,
/// with the ring of focus once the arrow keys have moved to it.
class NothingMenuRow extends StatelessWidget {
  /// A row in [states].
  const NothingMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.inset = 6,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether it is chosen, in a list where rows can be: a tick stands before
  /// the words, or keeps its room there. With an icon there it stands at the
  /// row's end. Null in a list of actions.
  final bool? chosen;

  /// An icon before the words.
  final Widget? leading;

  /// A key or an icon after them.
  final Widget? trailing;

  /// Whether it destroys something.
  final bool isDestructiveAction;

  /// How far the pill stands in from the sides.
  final double inset;

  /// Its look over [NothingThemeData.menuStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).menuStyle];
    final part = NothingPart(context, layers, {
      ...states,
      if (chosen ?? false) WidgetState.selected,
    });
    const tick = NothingIcon(NothingIcons.tick, size: 24);
    final lead =
        leading ??
        switch (chosen) {
          null => null,
          true => tick,
          false => const SizedBox(width: 24),
        };
    final c = part.colors;
    final own = isDestructiveAction ? part.dangerText : c.ink;
    final ink = part.ink(own);
    // A ground that the style has for a state is the pill's; the one it has for
    // every state is the panel's.
    final given = part.look.backgroundColor;
    final rest = NothingPart(context, layers, const {}).look.backgroundColor;
    final mark = given == rest ? null : given;
    final room = part.padding(
      EdgeInsets.symmetric(horizontal: part.isCompact ? 16 : 22, vertical: 8),
    );
    final aside = EdgeInsets.only(
      left: math.min(inset, room.left),
      right: math.min(inset, room.right),
    );
    return NothingPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: Padding(
        padding: aside,
        child: NothingSurface(
          face: NothingFace(
            fill: mark ?? part.rowMark,
            radius: math.min(12, part.corners.menu),
            focus: part.isFocused && !part.isDisabled ? 1 : 0,
            focusGap: -2,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.menuRowHeight),
            child: Padding(
              padding: room - aside,
              child: NothingOnFill(
                fill: mark,
                ink: ink,
                child: nothingWords(
                  Row(
                    children: [
                      if (lead case final glyph?) ...[
                        glyph,
                        SizedBox(
                          width:
                              (part.isCompact ? 11 : 15) -
                              (leading == null ? 2 : 0),
                        ),
                      ],
                      Expanded(child: label),
                      if (trailing case final end?) ...[
                        const SizedBox(width: 20),
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            color: mark == null
                                ? c.inkMuted.withValues(
                                    alpha: part.isDisabled ? 0.38 : 1,
                                  )
                                : ink.withValues(alpha: 0.76 * ink.a),
                          ),
                          child: end,
                        ),
                      ],
                      if (leading != null && (chosen ?? false)) ...[
                        const SizedBox(width: 20),
                        tick,
                      ],
                    ],
                  ),
                  style: part.text(part.type.body, ink),
                  icon: part.iconInk(own),
                  iconSize: part.look.iconSize ?? 22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice in the short list of a [NothingSelect.pill]: the one chosen is a
/// dark pill with a tick before its words. Not exported.
class NothingChoiceRow extends StatelessWidget {
  /// A row in [states].
  const NothingChoiceRow({
    super.key,
    required this.label,
    this.states = const {},
    required this.chosen,
    this.small = false,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether it is the one chosen.
  final bool chosen;

  /// Whether its words are as small as a button's.
  final bool small;

  /// Its look over [NothingThemeData.menuStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(
      context,
      [
        nothingItemStyle(style),
        nothingItemStyle(NothingTheme.of(context).menuStyle),
      ],
      {...states, if (chosen) WidgetState.selected},
    );
    final c = part.colors;
    final ink = part.ink(chosen ? c.onPlate : c.ink);
    final face = part.face(
      NothingFace(
        fill: chosen ? part.overSolid(c.plate) : part.rowMark,
        radius: math.min(21, part.corners.control),
        // On the dark one it would not be seen.
        focusGap: chosen ? 2 : -2,
      ),
    );
    return NothingPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: NothingSurface(
        face: face,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.isCompact ? 38 : 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: nothingWords(
              Row(
                children: [
                  if (chosen) ...[
                    NothingIcon(
                      NothingIcons.tick,
                      size: small ? 18 : 20,
                      weight: 2.2,
                    ),
                    SizedBox(width: small ? 11 : 10),
                  ],
                  Expanded(child: label),
                ],
              ),
              style: part.text(
                small ? part.type.secondary : part.type.body,
                ink,
              ),
              icon: part.iconInk(ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// One row of a [NothingMenu]: an action, or a line between actions.
///
/// {@category Actions}
typedef NothingMenuEntry = RawMenuEntry;

/// A menu of actions that opens from what [builder] draws.
///
/// ```dart
/// NothingMenu(
///   entries: [
///     NothingMenuEntry(label: 'Rename', onPressed: rename),
///     const NothingMenuEntry.divider(),
///     NothingMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => NothingIconButton.plain(
///     icon: const NothingIcon(NothingIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class NothingMenu extends StatelessWidget {
  /// A menu of [entries].
  const NothingMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.align = RawPopoverAlign.start,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<NothingMenuEntry> entries;

  /// Draws what opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The edge of what opens it that it lines up with: its start, or its end
  /// where it stands at the end of a row or a page.
  final RawPopoverAlign align;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.menuStyle]: the piece, the
  /// words and the icons.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'A NothingMenu opens no menu from a menu.',
    );
    final kept = nothingRowsWithRoom(entries);
    return RawPopover(
      motion: nothingOpeningMotion,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: align,
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => nothingMenuList(info, [
        for (final entry in entries)
          if (entry.divider)
            const NothingMenuLine()
          else
            _row(context, entry, info, kept: kept.contains(entry)),
      ], style: style),
    );
  }

  Widget _row(
    BuildContext context,
    NothingMenuEntry entry,
    RawPopoverInfo info, {
    required bool kept,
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
          nothingMenuEntryRow(entry, states, keepsRoom: kept, style: style),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The row of [entry] in a menu; one with a menu of its own ends in an arrow.
/// With [keepsRoom] a row without an icon or a tick keeps their room, so that
/// the words line up. Not exported.
Widget nothingMenuEntryRow(
  NothingMenuEntry entry,
  Set<WidgetState> states, {
  required bool keepsRoom,
  NothingStyle? style,
}) => NothingMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked ?? (keepsRoom ? false : null),
  leading: entry.leading,
  trailing: entry.isSubmenu
      ? const NothingIcon(NothingIcons.chevronEnd, size: 20)
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// The rows of [entries], and of the menus they open, that stand in a menu with
/// an icon or a tick. Not exported.
Set<NothingMenuEntry> nothingRowsWithRoom(List<NothingMenuEntry> entries) => {
  if (entries.any((entry) => entry.leading != null || entry.checked != null))
    ...entries,
  for (final entry in entries)
    if (entry.children case final inner?) ...nothingRowsWithRoom(inner),
};

/// The piece the rows of a menu stand on. Not exported.
Widget nothingMenuList(
  RawPopoverInfo info,
  List<Widget> rows, {
  NothingStyle? style,
}) => NothingMenuPanel(
  animation: info.animation,
  alignment: nothingOpensFrom(info),
  style: style,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 236,
      maxWidth: 320,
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
class NothingMenuLine extends StatelessWidget {
  /// The line.
  const NothingMenuLine({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = NothingTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: 1,
        child: ColoredBox(
          color: colors.ink.withValues(alpha: colors.isDark ? 0.055 : 0.11),
        ),
      ),
    );
  }
}

/// The arrow at the end of a field that opens a list, which turns with it. Not
/// exported.
class NothingOpenArrow extends StatelessWidget {
  /// The arrow of a list that [isOpen] or not.
  const NothingOpenArrow({super.key, required this.isOpen});

  /// Whether the list is open.
  final bool isOpen;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: isOpen ? 0.5 : 0,
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200),
    curve: nothingEase,
    child: IconTheme.merge(
      data: const IconThemeData(size: 20),
      child: NothingTheme.glyph(context, RawGlyph.expand),
    ),
  );
}

/// The closed field of a select or a date: what is chosen, and [icon] or the
/// arrow of a list. Not exported.
Widget nothingChoiceField(
  BuildContext context,
  List<NothingStyle?> layers,
  Set<WidgetState> states, {
  required String? shown,
  required String? hintText,
  NothingIconData? icon,
  bool isOpen = false,
}) {
  // While what it opened stands there, it is in use.
  final part = NothingPart(context, layers, {
    ...states,
    if (isOpen) WidgetState.focused,
  });
  final c = part.colors;
  final least = part.look.minimumSize;
  return NothingPressable(
    child: NothingSurface(
      face: nothingWellFace(context, part),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? nothingWellHeight(context, part),
        ),
        child: Padding(
          padding: part.padding(
            nothingWellRoom(
              context,
              part,
              EdgeInsetsDirectional.fromSTEB(
                part.isCompact ? 14 : 16,
                8,
                part.isCompact ? 14 : 16,
                8,
              ),
            ),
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
                    part.type.body,
                    part.ink(shown == null ? c.inkMuted : c.ink),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconTheme.merge(
                data: IconThemeData(color: part.iconInk(c.inkMuted)),
                child: icon == null
                    ? NothingOpenArrow(isOpen: isOpen)
                    : NothingIcon(icon, size: 20),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
