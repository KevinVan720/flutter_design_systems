import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/merge.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'dialog.dart';
import 'menu.dart';
import 'route_theme.dart';
import 'text_field.dart';

/// A command in a [HologramMenuBarMenu]. [HologramMenuBarItem.divider] is a
/// line between groups.
///
/// {@category Navigation}
@immutable
class HologramMenuBarItem {
  /// A command with a [label] that calls [onPressed].
  const HologramMenuBarItem({
    required this.label,
    this.onPressed,
    this.shortcut,
    this.checked,
    this.leading,
    this.isDestructiveAction = false,
  }) : _divider = false;

  /// A line between groups of commands.
  const HologramMenuBarItem.divider()
    : label = '',
      onPressed = null,
      shortcut = null,
      checked = null,
      leading = null,
      isDestructiveAction = false,
      _divider = true;

  /// The name.
  final String label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The shortcut to show at the end of the row. The app has to handle the keys
  /// itself.
  final String? shortcut;

  /// Whether it is on, for a command that switches something; null for all
  /// others.
  final bool? checked;

  /// An icon before the name.
  final Widget? leading;

  /// Whether it destroys something. The text has the danger colour then.
  final bool isDestructiveAction;

  final bool _divider;
}

/// A menu of a [HologramMenuBar].
///
/// {@category Navigation}
@immutable
class HologramMenuBarMenu {
  /// A menu with a [label] and [items].
  const HologramMenuBarMenu({required this.label, required this.items});

  /// The name in the bar.
  final String label;

  /// The commands.
  final List<HologramMenuBarItem> items;
}

/// The menus of a desktop app, in a bar at the top of the window.
///
/// The arrow keys move along the bar and through a menu.
///
/// {@category Navigation}
class HologramMenuBar extends StatelessWidget {
  /// A bar with [menus].
  const HologramMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
  });

  /// The menus.
  final List<HologramMenuBarMenu> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.menuBarStyle].
  ///
  /// Uses `backgroundColor` for the bar, `sideColor` for the line below it and
  /// the open menu's name, `foregroundColor` and `textStyle` for the names, and
  /// `mouseCursor`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.menuBarStyle];
    final rest = RawStyleOf(layers, const {});
    // A glyph on one row gives every row its room.
    final lead = menus.any((m) => m.items.any((i) => i.leading != null));
    return RawMenuBar(
      semanticLabel: semanticLabel,
      mouseCursor: hologramCursor(layers),
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.label,
            children: [
              for (final item in menu.items)
                if (item._divider)
                  const RawMenuEntry.divider()
                else
                  RawMenuEntry(
                    label: item.label,
                    onPressed: item.onPressed,
                    shortcut: item.shortcut,
                    checked: item.checked,
                    leading: item.leading,
                    isDestructiveAction: item.isDestructiveAction,
                  ),
            ],
          ),
      ],
      barBuilder: (context, items) => ColoredBox(
        color: rest.backgroundColor ?? c.room,
        child: HologramSurface(
          kind: HologramSurfaceKind.header,
          color: rest.sideColor,
          effects: rest.effects,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 5),
            // The bar fills its width; its menus start at the start.
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(spacing: 2, children: items),
            ),
          ),
        ),
      ),
      dividerBuilder: (context) => const MenuRule(),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return HologramMenuRow(
            label: entry.labelWidget ?? Text(entry.label),
            states: states,
            chosen: entry.checked ?? false,
            leading: entry.leading ?? (lead ? const SizedBox() : null),
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
            isDestructiveAction: entry.isDestructiveAction,
          );
        }
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final look = RawStyleOf(layers, states);
        final off = states.contains(WidgetState.disabled);
        return RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: HologramSurface(
            kind: HologramSurfaceKind.segment,
            states: {...states, if (open) WidgetState.selected},
            color: look.sideColor,
            effects: look.effects,
            radius: 7,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: theme.density.height(32)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  entry.label,
                  maxLines: 1,
                  style: theme.textTheme.label
                      .copyWith(
                        // A title waits in full ink, as a command does; the
                        // open one is lit, an off one faint.
                        color: off
                            ? c.inkFaint
                            : (look.foregroundColor ?? c.ink),
                      )
                      .merge(look.textStyle),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
        child: HologramPanel(
          animation: info.animation,
          buildDown: info.side == RawPopoverSide.below,
          child: MenuColumn(maxHeight: info.maxSize.height, items: items),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('menus', menus.length));
  }
}

/// A command in a [HologramCommandPalette].
///
/// {@category Navigation}
@immutable
class HologramCommand {
  /// A command with a [label] that calls [onPressed].
  const HologramCommand({
    required this.label,
    this.onPressed,
    this.group,
    this.keywords = const [],
    this.shortcut,
    this.icon,
  });

  /// The name.
  final String label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The heading it is listed under.
  final String? group;

  /// Other words that find it.
  final List<String> keywords;

  /// The shortcut to show at the end of the row.
  final String? shortcut;

  /// An icon before the name.
  final Widget? icon;
}

/// A search through the commands of an app.
///
/// The best match is first, the arrow keys move through the list, and Enter
/// runs a command. [showHologramCommandPalette] opens it over the page.
///
/// {@category Navigation}
class HologramCommandPalette extends StatelessWidget {
  /// A search through [commands].
  const HologramCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// The commands.
  final List<HologramCommand> commands;

  /// Called with the chosen command, instead of its
  /// [HologramCommand.onPressed].
  final ValueChanged<HologramCommand>? onSelected;

  /// Shown while the search field is empty; null uses "Search" in the user's
  /// language.
  final String? hintText;

  /// The text when nothing matches; null uses "No results" in the user's
  /// language.
  final String? emptyText;

  /// Whether the search field takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [HologramThemeData.commandPaletteStyle].
  ///
  /// Uses `sideColor` for the surface and its border, `maximumSize` for the
  /// width, `borderRadius` and `mouseCursor`.
  final RawStyle? style;

  RawCommandPalette _body(BuildContext context, ValueChanged<RawCommand>? run) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final said = hintText ?? l.searchFieldLabel;
    return RawCommandPalette(
      mouseCursor: hologramCursor([style, theme.commandPaletteStyle]),
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            onPressed: command.onPressed,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.shortcut,
            enabled: command.onPressed != null,
            leading: command.icon,
            data: command,
          ),
      ],
      autofocus: autofocus,
      onSelected: run,
      fieldBuilder: (context, field) => HologramTextField(
        controller: field.controller,
        focusNode: field.focusNode,
        hintText: said,
        semanticLabel: said,
        leading: HologramTheme.glyph(context, RawGlyph.search),
        onEditingComplete: field.submit,
      ),
      itemBuilder: (context, command, states) => HologramMenuRow(
        label: Text(command.label),
        leading: command.leading,
        trailing: command.shortcut == null ? null : Text(command.shortcut!),
        states: {...states, if (!command.enabled) WidgetState.disabled},
      ),
      groupBuilder: (context, group) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 4),
        child: Semantics(
          header: true,
          child: Text(
            group,
            maxLines: 1,
            style: theme.textTheme.caption.copyWith(color: c.inkMuted),
          ),
        ),
      ),
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          emptyText ?? l.noResultsLabel,
          style: theme.textTheme.body.copyWith(color: c.inkMuted),
        ),
      ),
      layoutBuilder: (context, field, results) => RawScrollingBody(
        // A row at least; with less, the field scrolls away with the list.
        minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
        childMayScroll: true,
        top: Padding(padding: const EdgeInsets.all(10), child: field),
        bottom: const SizedBox(height: 8),
        child: results,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _paletteWindow(
    context,
    style,
    _body(
      context,
      onSelected == null
          ? null
          : (c) => onSelected!(c.data! as HologramCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

Widget _paletteWindow(BuildContext context, RawStyle? style, Widget child) {
  final theme = HologramTheme.of(context);
  final look = RawStyleOf([style, theme.commandPaletteStyle], const {});
  final widest = look.maximumSize?.width;
  return ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: widest == null || widest.isInfinite ? 560 : widest,
    ),
    child: HologramSurface(
      kind: HologramSurfaceKind.float,
      color: look.sideColor,
      effects: look.effects,
      radius: hologramRadiusOf(look, hologramRounder(theme.panelRadius, 2)),
      build:
          HologramMerge.resolve(context, kind: HologramCommandPalette) ==
              HologramMerge.merge
          ? HologramMaterialize.maybeOf(context)
          : null,
      child: child,
    ),
  );
}

/// Opens a [HologramCommandPalette] with [commands] over the page.
///
/// A chosen command closes it and then runs. Escape or a tap outside closes it
/// too.
///
/// {@category Navigation}
Future<void> showHologramCommandPalette(
  BuildContext context, {
  required List<HologramCommand> commands,
  String? hintText,
  String? emptyText,
  RawStyle? style,
}) async {
  final theme = HologramTheme.of(context);
  final l = RawWidgetsLocalizations.of(context);
  final dressed = hologramRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<RawCommand>(
        RawModalDialogRoute<RawCommand>(
          motion: theme.motion.materialize,
          closeMotion: const RawMotion.timed(
            duration: Duration(milliseconds: 160),
            curve: Curves.easeInQuad,
          ),
          semanticLabel: l.commandPaletteLabel,
          barrierBuilder: (context, animation) => dressed(
            Builder(
              builder: (context) => HologramScrim(
                animation: animation,
                theme: HologramTheme.of(context),
              ),
            ),
          ),
          builder: (context, details) => dressed(
            HologramMaterialize(
              animation: details.animation,
              child: RawAboveKeyboard(
                child: SafeArea(
                  child: RawSteadyAlign(
                    alignment: const Alignment(0, -0.6),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Builder(
                        builder: (context) => _paletteWindow(
                          context,
                          style,
                          HologramCommandPalette(
                            commands: commands,
                            hintText: hintText,
                            emptyText: emptyText,
                            autofocus: true,
                            style: style,
                          )._body(context, (c) => Navigator.of(context).pop(c)),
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
  chosen?.onPressed?.call();
}
