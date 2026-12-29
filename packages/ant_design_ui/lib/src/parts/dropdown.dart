import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_sheet.dart';
import 'common.dart';
import 'opening.dart';

/// One row of an [AntDropdown]: an action, a list of its own, a name over some
/// actions, or a line between them.
///
/// {@category Actions}
@immutable
class AntDropdownItem extends RawMenuEntry {
  /// An action called [label], or a list of [children].
  const AntDropdownItem({
    required super.label,
    this.description,
    Widget? icon,
    String? extra,
    super.checked,
    super.children,
    bool danger = false,
    super.onPressed,
    this.closesMenu = true,
  }) : isHeader = false,
       _divider = false,
       super(leading: icon, shortcut: extra, isDestructiveAction: danger);

  /// The name of the actions under it.
  const AntDropdownItem.header(String label)
    : description = null,
      closesMenu = true,
      isHeader = true,
      _divider = false,
      super(label: label);

  /// A line between two groups of actions.
  const AntDropdownItem.divider()
    : description = null,
      closesMenu = true,
      isHeader = false,
      _divider = true,
      super(label: '');

  /// A line under the label that says more.
  final String? description;

  /// Whether the list closes as the action is chosen. Leave it open where
  /// several may be on.
  final bool closesMenu;

  /// Whether it is the name of the actions under it.
  final bool isHeader;

  final bool _divider;

  /// An icon before the label.
  Widget? get icon => leading;

  /// Quiet words at the row's end, usually its keys.
  String? get extra => shortcut;

  /// Whether it destroys something.
  bool get danger => isDestructiveAction;

  @override
  bool get divider => _divider;
}

/// A list of actions that opens from what [builder] draws. On a phone the
/// actions come up from its foot instead.
///
/// ```dart
/// AntDropdown(
///   items: [
///     AntDropdownItem(
///       label: 'Rename',
///       icon: const AntIcon(AntIcons.editOutlined),
///       onPressed: rename,
///     ),
///     const AntDropdownItem.divider(),
///     AntDropdownItem(label: 'Delete', danger: true, onPressed: delete),
///   ],
///   builder: (context, anchor) => AntButton(
///     onPressed: anchor.toggle,
///     child: const Text('More'),
///   ),
/// )
/// ```
///
/// {@category Actions}
class AntDropdown extends StatefulWidget {
  /// A list of [items].
  const AntDropdown({
    super.key,
    required this.items,
    required this.builder,
    this.alignEnd = false,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<AntDropdownItem> items;

  /// Draws what opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Whether its end stands under the end of what opened it, for a button at
  /// the end of a row.
  final bool alignEnd;

  /// What a screen reader calls the list.
  final String? semanticLabel;

  /// Its look over [AntThemeData.dropdownStyle]: the piece, the words and the
  /// icons.
  final AntStyle? style;

  @override
  State<AntDropdown> createState() => _AntDropdownState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'at the end'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _AntDropdownState extends State<AntDropdown> {
  final MenuController _controller = MenuController();
  bool _sheet = false;

  Future<void> _showSheet() async {
    if (_sheet) return;
    setState(() => _sheet = true);
    await antShowActions(
      context,
      widget.items,
      semanticLabel: widget.semanticLabel,
    );
    if (mounted) setState(() => _sheet = false);
  }

  @override
  Widget build(BuildContext context) {
    if (AntTheme.of(context).isMobile) {
      return widget.builder(
        context,
        RawOverlayAnchor(
          controller: _controller,
          isOpen: _sheet,
          open: _showSheet,
          close: () {},
          toggle: _showSheet,
        ),
      );
    }
    return RawPopover(
      controller: _controller,
      motion: antPopoverMotion,
      arrowKeyNavigation: true,
      semanticLabel: widget.semanticLabel,
      placement: RawPopoverPlacement(
        align: widget.alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: 4,
        margin: 8,
        matchAnchorWidth: false,
        maxWidth: antDropdownWidth,
      ),
      anchorBuilder: widget.builder,
      overlayBuilder: (context, info) => AntDropdownList(
        items: widget.items,
        info: info,
        close: info.closeFor,
        style: widget.style,
        minWidth: info.anchorRect.width,
      ),
    );
  }
}

/// How wide a list is at most. Not exported.
const double antDropdownWidth = 360;

/// The rows of a list on their piece. Not exported.
class AntDropdownList extends StatelessWidget {
  /// The rows [items].
  const AntDropdownList({
    super.key,
    required this.items,
    required this.info,
    required this.close,
    required this.style,
    this.minWidth = 0,
  });

  /// The rows.
  final List<RawMenuEntry> items;

  /// Where the piece stands.
  final RawPopoverInfo info;

  /// Closes every list that is open.
  final ValueChanged<RawOpenChangeReason> close;

  /// The list's look.
  final AntStyle? style;

  /// How wide it is at least.
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final icons = items.any((item) => item.leading != null);
    final here = items
        .where((item) => (item.checked ?? false) && item.onPressed != null)
        .firstOrNull;
    return AntFloating(
      info: info,
      layers: [style, AntTheme.of(context).dropdownStyle],
      child: ConstrainedBox(
        constraints: BoxConstraints(
          // As wide as what opened it, up to the widest a list gets.
          minWidth: math.min(minWidth, antDropdownWidth),
          maxWidth: antDropdownWidth,
          maxHeight: info.maxSize.height,
        ),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in items)
                  if (item.divider)
                    const _Line()
                  else if (item is AntDropdownItem && item.isHeader)
                    _Header(item.label)
                  else if (item.isSubmenu)
                    _Sublist(
                      item: item,
                      icons: icons,
                      style: style,
                      close: close,
                    )
                  else
                    _Action(
                      item: item,
                      icons: icons,
                      style: style,
                      opensHere: item == here,
                      onPressed: item.onPressed == null
                          ? null
                          : () {
                              if (item is! AntDropdownItem || item.closesMenu) {
                                close(RawOpenChangeReason.itemPress);
                              }
                              item.onPressed!();
                            },
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: AntHairline(color: AntTheme.of(context).colors.split),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, const [], const {});
    return Semantics(
      header: true,
      child: Padding(
        padding: antRowPadding(part),
        child: Text(
          text,
          style: part.type.base.copyWith(color: part.colors.textTertiary),
        ),
      ),
    );
  }
}

/// The room in a list's row. Not exported.
EdgeInsets antRowPadding(AntPart part) => EdgeInsets.symmetric(
  horizontal: part.metrics.sm,
  vertical:
      (part.metrics.controlHeight -
          part.type.base.fontSize! * part.type.base.height!) /
      2,
);

// An action's row.
class _Action extends StatefulWidget {
  const _Action({
    required this.item,
    required this.icons,
    required this.style,
    required this.opensHere,
    required this.onPressed,
  });

  final RawMenuEntry item;
  final bool icons, opensHere;
  final AntStyle? style;
  final VoidCallback? onPressed;

  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> {
  final FocusNode _focus = FocusNode(debugLabel: 'AntDropdownItem');
  // Whether a pointer has been on it.
  bool _met = false;

  @override
  void initState() {
    super.initState();
    // The arrow keys go on from what is on.
    if (widget.opensHere) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return RawMenuRow(
      focusNode: _focus,
      onPressed: widget.onPressed,
      onPointerOver: () => _met = true,
      checked: item.checked,
      semanticLabel: item.label,
      semanticHint: item is AntDropdownItem ? item.description : null,
      mouseCursor: AntPart.cursor([
        widget.style,
      ], enabled: widget.onPressed != null),
      builder: (context, states) => AntRow.item(
        item,
        // What is on shows that, and not that the keys start there.
        states: widget.opensHere && !_met
            ? states.difference(const {WidgetState.hovered})
            : states,
        icons: widget.icons,
        style: widget.style,
      ),
    );
  }
}

// A row that opens its own rows beside it, under a pointer that rests on it or
// with the arrow that points there.
class _Sublist extends StatefulWidget {
  const _Sublist({
    required this.item,
    required this.icons,
    required this.style,
    required this.close,
  });

  final RawMenuEntry item;
  final bool icons;
  final AntStyle? style;
  final ValueChanged<RawOpenChangeReason> close;

  @override
  State<_Sublist> createState() => _SublistState();
}

class _SublistState extends State<_Sublist> {
  final MenuController _menu = MenuController();
  final FocusNode _focus = FocusNode(debugLabel: 'AntDropdownItem');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _key(KeyEvent event, {required bool inside}) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final toward = ltr
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final back = ltr
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    if (!inside && event.logicalKey == toward) {
      _menu.open();
      return KeyEventResult.handled;
    }
    if (inside && event.logicalKey == back) {
      _menu.close();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => RawPopover(
    controller: _menu,
    motion: antPopoverMotion,
    arrowKeyNavigation: true,
    semanticLabel: widget.item.label,
    placement: const RawPopoverPlacement(
      side: RawPopoverSide.end,
      gap: 8,
      margin: 8,
      matchAnchorWidth: false,
      maxWidth: antDropdownWidth,
    ),
    anchorBuilder: (context, anchor) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => _key(event, inside: false),
      child: RawMenuRow(
        focusNode: _focus,
        onPressed: anchor.open,
        onPointerOver: anchor.open,
        expanded: anchor.isOpen,
        semanticLabel: widget.item.label,
        builder: (context, states) => AntRow.item(
          widget.item,
          states: {...states, if (anchor.isOpen) WidgetState.hovered},
          icons: widget.icons,
          style: widget.style,
        ),
      ),
    ),
    overlayBuilder: (context, info) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _key(event, inside: true),
      child: AntDropdownList(
        items: widget.item.children!,
        info: info,
        close: (reason) {
          _menu.close();
          widget.close(reason);
        },
        style: widget.style,
      ),
    ),
  );
}

/// The states of an option in a list that a field opened: the row that Enter
/// takes and the one under the pointer look the same, with no ring. Not exported.
Set<WidgetState> antOptionStates(Set<WidgetState> states) =>
    states.contains(WidgetState.focused)
    ? {
        ...states.difference(const {WidgetState.focused}),
        WidgetState.hovered,
      }
    : states;

/// One row: an icon, its words with a line under them, what stands at its end.
/// Not exported.
class AntRow extends StatelessWidget {
  /// A row that says [label].
  const AntRow({
    super.key,
    required this.label,
    this.description,
    this.leading,
    this.trailing,
    this.chosen = false,
    this.strongWhenChosen = false,
    this.danger = false,
    required this.states,
    this.icons = false,
    this.style,
  });

  /// The row of [item].
  AntRow.item(
    RawMenuEntry item, {
    super.key,
    required this.states,
    required this.icons,
    this.style,
  }) : label = item.labelWidget ?? Text(item.label),
       description = item is AntDropdownItem ? item.description : null,
       leading = item.leading,
       trailing = item.isSubmenu
           ? const AntIcon(AntIcons.rightOutlined)
           : item.shortcut == null
           ? null
           : Text(item.shortcut!),
       chosen = item.checked ?? false,
       strongWhenChosen = false,
       danger = item.isDestructiveAction;

  /// Its words.
  final Widget label;

  /// A line under them.
  final String? description;

  /// An icon before them.
  final Widget? leading;

  /// What stands at the end.
  final Widget? trailing;

  /// Whether it is on.
  final bool chosen;

  /// Whether it is strong and black then, as in a field's list, and not blue.
  final bool strongWhenChosen;

  /// Whether it destroys something.
  final bool danger;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether a row of its list has an icon, so that all words line up.
  final bool icons;

  /// The list's look over [AntThemeData.dropdownStyle].
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(
      context,
      [antItemStyle(style), antItemStyle(AntTheme.of(context).dropdownStyle)],
      {...states, if (chosen) WidgetState.selected},
    );
    final c = part.colors;
    final over = part.isHovered || part.isPressed || part.isFocused;
    final red = danger && !part.isDisabled;
    final ink = part.ink(
      red
          ? (over ? c.onSolid : c.error.base)
          : chosen && !part.isDisabled && !strongWhenChosen
          ? c.primary.base
          : part.inkOwn,
    );
    final Color fill;
    if (part.isDisabled) {
      fill = chosen ? c.fillTertiary : c.fillTertiary.withValues(alpha: 0);
    } else if (red) {
      fill = c.error.base.withValues(alpha: over ? null : 0);
    } else if (chosen) {
      fill = over ? c.primary.bgHover : c.primary.bg;
    } else {
      fill = c.fillTertiary.withValues(alpha: over ? null : 0);
    }
    final more = description;
    final small = part.type.small;
    final line = part.type.base.fontSize! * part.type.base.height!;
    // An icon stands on the first line's letters.
    Widget first(Widget child) => SizedBox(
      height: MediaQuery.textScalerOf(context).scale(line),
      child: Center(widthFactor: 1, child: child),
    );
    final sign = part.look.iconSize ?? small.fontSize!;
    return AntPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        AntFace(fill: fill, radius: part.corners.sm, focusGap: -3),
        child: Padding(
          padding: antRowPadding(part),
          child: AntWords(
            style: part.text(
              strongWhenChosen && chosen
                  ? part.type.base.copyWith(fontWeight: FontWeight.w600)
                  : part.type.base,
              ink,
            ),
            icon: part.iconInk(ink),
            iconSize: sign,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icons) ...[
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.textScalerOf(context)
                          .scale(part.type.base.fontSize!),
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: leading == null ? null : first(leading!),
                    ),
                  ),
                  SizedBox(width: part.metrics.xs),
                ],
                Expanded(
                  child: more == null
                      ? label
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            label,
                            Text(
                              more,
                              style: small.copyWith(
                                color: part.isDisabled
                                    ? c.textQuaternary
                                    : red && over
                                    ? c.onSolid
                                    : c.textTertiary,
                              ),
                            ),
                          ],
                        ),
                ),
                if (trailing case final end?) ...[
                  SizedBox(width: part.metrics.base),
                  first(
                    DefaultTextStyle.merge(
                      style: small.copyWith(
                        color: part.isDisabled
                            ? c.textQuaternary
                            : red && over
                            ? c.onSolid
                            : c.textTertiary,
                      ),
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: part.isDisabled
                              ? c.textQuaternary
                              : c.textTertiary,
                        ),
                        child: end,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The rows [items] on a sheet at a phone's foot; those with rows of their own
/// open a sheet of those. Not exported.
Future<void> antShowActions(
  BuildContext context,
  List<RawMenuEntry> items, {
  String? semanticLabel,
}) {
  final title = items
      .where((item) => item is AntDropdownItem && item.isHeader)
      .firstOrNull;
  return showAntActionSheet(
    context: context,
    extra: title == null ? null : Text(title.label),
    semanticLabel: semanticLabel,
    actions: [
      for (final item in items)
        if (!item.divider && !(item is AntDropdownItem && item.isHeader))
          AntAction(
            item.label,
            description: item is AntDropdownItem ? item.description : null,
            danger: item.isDestructiveAction,
            chosen: item.checked ?? false,
            onPressed: item.isSubmenu
                ? () {
                    if (!context.mounted) return;
                    antShowActions(context, item.children!);
                  }
                : item.onPressed,
          ),
    ],
  );
}

/// The piece of a menu whose rows are made elsewhere. Not exported.
class AntMenuPiece extends StatelessWidget {
  /// A piece with [rows].
  const AntMenuPiece({
    super.key,
    required this.info,
    required this.style,
    required this.rows,
  });

  /// Where it stands.
  final RawPopoverInfo info;

  /// Its look.
  final AntStyle? style;

  /// The rows.
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => AntFloating(
    info: info,
    layers: [style, AntTheme.of(context).dropdownStyle],
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: antDropdownWidth,
        maxHeight: info.maxSize.height,
      ),
      child: IntrinsicWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    ),
  );
}

/// The line between two groups of rows. Not exported.
class AntMenuLine extends StatelessWidget {
  /// A line.
  const AntMenuLine({super.key});

  @override
  Widget build(BuildContext context) => const _Line();
}
