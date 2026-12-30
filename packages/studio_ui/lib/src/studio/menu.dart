/// Menus: [StudioMenu], which a button opens, [StudioMenuBar] for a desktop app and [StudioCommandPalette] to find an
/// action by typing.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/corners.dart';
import 'parts/strip.dart';
import 'route_theme.dart';
import 'select.dart';
import 'surface.dart';
import 'text_field.dart';
import 'theme.dart';
import 'words.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'pointer_light.dart';

/// An action in a menu.
///
/// ```dart
/// StudioMenuItem(label: Text('Rename'), icon: const Icon(LucideIcons.pencil), onPressed: rename)
/// ```
@immutable
class StudioMenuItem {
  /// An action with [label].
  const StudioMenuItem({
    required this.label,
    required this.onPressed,
    this.icon,
    this.semanticLabel,
    this.checked,
    this.shortcut,
    this.isDestructiveAction = false,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Whether it is the current choice, with a light at its end that is on or off. Null for an action that is no choice,
  /// without a light.
  final bool? checked;

  /// The name for a screen reader and for finding it by typing; null uses the text of [label]. Give it when [label] is
  /// no [Text].
  final String? semanticLabel;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show at the end, as `⌘ R`. The menu doesn't listen for it.
  final String? shortcut;

  /// Whether it destroys something; its label is then in the danger colour.
  final bool isDestructiveAction;

  String? get _said => semanticLabel ?? studioPlainText(label);
}

/// A menu that opens below a button. [builder] makes the button, which calls `toggle`.
///
/// The down arrow key opens it too. The arrow keys move through the items, typing a letter goes to the next one that
/// begins with it, and Escape closes the menu.
///
/// ```dart
/// StudioMenu(items: [StudioMenuItem(label: Text('Rename'), onPressed: rename)], builder: (context, toggle, open) => StudioIconButton(icon: const Icon(LucideIcons.ellipsis), tooltip: 'More', selected: open, onPressed: toggle))
/// ```
class StudioMenu extends StatelessWidget {
  /// A menu with [items].
  const StudioMenu({
    super.key,
    required this.items,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.menu].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The actions, in order.
  final List<StudioMenuItem> items;

  /// Builds the button that opens the menu, with a function to open and close it and whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// The name of the menu for a screen reader.
  final String? semanticLabel;

  /// Whether the menu stands at the end of the button instead of its start.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.menu,
    child: _build(context),
  );

  Widget _build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
      stiffness: StudioTheme.of(context).motion.overlay.stiffness,
    ),
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: StudioSpacing.tight,
      margin: StudioSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent ||
            event.logicalKey != LogicalKeyboardKey.arrowDown ||
            anchor.isOpen) {
          return KeyEventResult.ignored;
        }
        anchor.open();
        return KeyEventResult.handled;
      },
      child: builder(context, anchor.toggle, anchor.isOpen),
    ),
    overlayBuilder: (context, info) => FadeTransition(
      opacity: info.animation,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
        child: IntrinsicWidth(
          child: StudioMenuList<int>(
            showLamps: false,
            items: [
              for (final (i, item) in items.indexed)
                StudioMenuEntry(
                  value: i,
                  label: item.label,
                  semanticLabel: item.semanticLabel,
                  icon: item.icon,
                  shortcut: item.shortcut,
                  enabled: item.onPressed != null,
                  checked: item.checked,
                  isDestructiveAction: item.isDestructiveAction,
                ),
            ],
            onChosen: (i) {
              info.close();
              items[i].onPressed?.call();
            },
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'));
  }
}

/// One menu of a [StudioMenuBar].
///
/// ```dart
/// StudioMenuBarMenu(Text('Episode'), [StudioMenuItem(label: Text('New'), shortcut: '⌘ N', onPressed: create)])
/// ```
@immutable
class StudioMenuBarMenu {
  /// A menu with the title [label].
  const StudioMenuBarMenu(this.label, this.items, {this.semanticLabel});

  /// The title: a [Text] or any widget.
  final Widget label;

  /// The name for a screen reader; null uses the text of [label]. Give it when [label] is no [Text].
  final String? semanticLabel;

  /// The actions, in order.
  final List<StudioMenuItem> items;
}

/// A menu bar for a desktop app. The left and right arrow keys move between the menus, up and down inside of one.
///
/// ```dart
/// StudioMenuBar(menus: [StudioMenuBarMenu(Text('Episode'), [StudioMenuItem(label: Text('New'), onPressed: create)])])
/// ```
class StudioMenuBar extends StatelessWidget {
  /// A menu bar with [menus].
  const StudioMenuBar({super.key, required this.menus, this.style});

  /// The menus, in order.
  final List<StudioMenuBarMenu> menus;

  /// Its style, over [StudioComponentThemes.menuBar].
  ///
  /// Doesn't use `iconColor` and `iconSize`. Also uses `motion`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.components.menuBar];
    final bar = RawStyleOf(layers, const {});
    // Its titles stand a recess inset in from the bar's edges; where a finger
    // reaches them the bar grows so each title is a finger's floor tall.
    final height = math.max(
      bar.heightOf(40.0),
      RawTapTargets.of(context).sizeOn().height + 2 * StudioMetrics.recessInset,
    );
    // A style's widths hold the bar; its height is the one above.
    final sized = bar.box(Size.zero);
    return RawMenuBar(
      menus: [
        for (final menu in menus)
          RawMenuEntry(
            label: menu.semanticLabel ?? studioPlainText(menu.label) ?? '',
            labelWidget: menu.label,
            children: [
              for (final item in menu.items)
                RawMenuEntry(
                  label: item._said ?? '',
                  labelWidget: item.label,
                  onPressed: item.onPressed,
                  shortcut: item.shortcut,
                  checked: item.checked,
                  isDestructiveAction: item.isDestructiveAction,
                  data: item,
                ),
            ],
          ),
      ],
      barBuilder: (context, items) => ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: sized.minWidth,
          maxWidth: sized.maxWidth,
        ),
        child: StudioSurface(
          decoration: bar.frameOn(
            c.panelDecoration.copyWith(
              radius: theme.radiusSmall,
              fill: bar.backgroundColor,
              brushed: true,
            ),
          ),
          child: SizedBox(
            height: height,
            child: Padding(
              padding:
                  bar.padding(Directionality.of(context)) ??
                  const EdgeInsets.symmetric(
                    horizontal: StudioSpacing.tight,
                    vertical: StudioMetrics.recessInset,
                  ),
              child: StudioStrip(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          final item = entry.data as StudioMenuItem?;
          return StudioMenuRow(
            label: entry.labelWidget ?? Text(entry.label),
            icon: item?.icon,
            isDestructiveAction: entry.isDestructiveAction,
            states: states,
            chosen: entry.checked ?? false,
            showLamp: entry.checked != null,
            trailing: entry.shortcut == null ? null : Text(entry.shortcut!),
          );
        }
        final layered = RawStyleOf(layers, states);
        final open =
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.pressed);
        final ink = open ? c.litLegend : layered.foregroundColor ?? c.legend;
        return AnimatedStudioSurface(
          style: layered,
          states: states,
          motion: StudioTheme.of(context).motion.lamp,
          decoration: c.recessDecoration.copyWith(
            radius: theme.radiusSmall - 1,
            presence: open || states.contains(WidgetState.hovered) ? 1 : 0,
            focus: studioEdgeLight(c, states),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StudioSpacing.medium,
            ),
            child: Center(
              widthFactor: 1,
              child: RawCapCenter(
                capHeightFactor: theme.capHeightFactor,
                child: IconTheme.merge(
                  data: IconThemeData(color: ink),
                  child: StudioSlotText(
                    entry.labelWidget ?? Text(entry.label),
                    maxLines: 1,
                    style: layered.text(
                      theme.textTheme.label.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => FadeTransition(
        opacity: info.animation,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 220,
            maxWidth: 320,
            maxHeight: info.maxSize.height,
          ),
          child: StudioListBezel(
            child: IntrinsicWidth(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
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

/// A command of a [StudioCommandPalette].
///
/// ```dart
/// StudioCommand(label: 'New episode', group: 'Episodes', shortcut: '⌘ N', onPressed: create)
/// ```
@immutable
class StudioCommand {
  /// A command with [label].
  const StudioCommand({
    required this.label,
    required this.onPressed,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const [],
  });

  /// The label.
  final String label;

  /// Called when it is chosen; null disables it.
  final VoidCallback? onPressed;

  /// The heading it stands below.
  final String? group;

  /// An icon before the label.
  final Widget? icon;

  /// The keyboard shortcut to show at the end. The palette doesn't listen for it.
  final String? shortcut;

  /// Other words that find it too.
  final List<String> keywords;
}

/// A command palette: a search field with a list of commands that gets shorter as the user types. The arrow keys move
/// through the list and Enter runs the highlighted command. To show it over a page, use [showStudioCommandPalette].
///
/// ```dart
/// StudioCommandPalette(commands: commands, onSelected: (c) => c.onPressed?.call())
/// ```
class StudioCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const StudioCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hint,
    this.emptyText,
    this.autofocus = false,
    this.style,
  });

  /// The commands, in order.
  final List<StudioCommand> commands;

  /// Called with the command the user chose.
  final ValueChanged<StudioCommand>? onSelected;

  /// The text in the empty search field; null uses [StudioLocalizations.commandPaletteHintText], "Type a command or
  /// search".
  final String? hint;

  /// The text of the list when nothing matches; null says "No commands match" in the user's language.
  final String? emptyText;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [StudioComponentThemes.commandPalette].
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final StudioStyle? style;

  RawCommandPalette _body(ValueChanged<RawCommand>? run) => RawCommandPalette(
    commands: [
      for (final c in commands)
        RawCommand(
          label: c.label,
          onPressed: c.onPressed,
          group: c.group,
          keywords: c.keywords,
          shortcut: c.shortcut,
          enabled: c.onPressed != null,
          data: c,
        ),
    ],
    autofocus: autofocus,
    onSelected: run,
    fieldBuilder: (context, field) => StudioTextField(
      controller: field.controller,
      focusNode: field.focusNode,
      hintText: hint ?? StudioLocalizations.of(context).commandPaletteHintText,
      semanticLabel:
          hint ?? StudioLocalizations.of(context).commandPaletteHintText,
      textCapitalization: TextCapitalization.none,
      prefixIcon: const StudioGlyph(RawGlyph.search),
      // Enter runs the lit command and the search keeps the keyboard.
      onEditingComplete: field.submit,
    ),
    itemBuilder: (context, command, states) {
      final c = command.data! as StudioCommand;
      return StudioMenuRow(
        label: Text(c.label),
        icon: c.icon,
        states: states,
        trailing: c.shortcut == null ? null : Text(c.shortcut!),
      );
    },
    groupBuilder: (context, group) {
      final theme = StudioTheme.of(context);
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          StudioSpacing.medium,
          StudioSpacing.medium,
          StudioSpacing.medium,
          StudioSpacing.tight,
        ),
        child: StudioLegend(Text(group), color: theme.colors.onDisplayMuted),
      );
    },
    emptyBuilder: (context) {
      final theme = StudioTheme.of(context);
      return Padding(
        padding: const EdgeInsets.all(StudioSpacing.medium),
        child: Text(
          emptyText ?? StudioLocalizations.of(context).commandPaletteEmptyLabel,
          style: theme.textTheme.secondary.copyWith(
            color: theme.colors.onDisplayMuted,
          ),
        ),
      );
    },
    layoutBuilder: (context, field, results) => RawScrollingBody(
      // A row at least; with less, the field scrolls away with the list.
      minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
      childMayScroll: true,
      top: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: StudioSpacing.small),
        ],
      ),
      child: StudioSurface(
        decoration: StudioTheme.of(context).colors.displayDecoration
            .copyWith(radius: StudioTheme.of(context).radiusBank),
        child: RawClipRRect(
          borderRadius: BorderRadius.circular(
            StudioTheme.of(context).radiusBank,
          ),
          child: Padding(
            padding: const EdgeInsets.all(StudioMetrics.recessInset),
            child: results,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => _panel(
    context,
    style,
    _body(
      onSelected == null ? null : (c) => onSelected!(c.data! as StudioCommand),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('commands', commands.length))
      ..add(StringProperty('hint', hint));
  }
}

Widget _panel(BuildContext context, StudioStyle? style, Widget child) {
  final theme = StudioTheme.of(context);
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  final layered = RawStyleOf([
    style,
    theme.components.commandPalette,
  ], const {});
  final outer = studioOuterCorners(
    theme,
    layered,
    theme.radiusPanel,
    Directionality.of(context),
  );
  return ConstrainedBox(
    constraints: layered.within(const BoxConstraints(maxWidth: 560)),
    child: DecoratedBox(
      decoration: studioShadowed(
        radii: outer,
        own: BorderRadius.circular(theme.radiusPanel),
        shadows: [
          BoxShadow(
            color: c.shadow.withValues(alpha: night ? 0.6 : 0.3),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: StudioSurface(
        decoration: layered.on(
          c.panelDecoration.copyWith(radius: theme.radiusPanel, brushed: true),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(StudioSpacing.medium),
          // A style's `textStyle` over the palette's words.
          // The palette is a plate: a key on it sits in a socket.
          child: StudioGroundScope(
            ground: StudioGround.plate,
            child: DefaultTextStyle.merge(
              style: layered.textStyle,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Shows a [StudioCommandPalette] with [commands] over the page and runs the chosen command. [hint] is the text of the
/// empty search field.
///
/// [style] doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
///
/// ```dart
/// showStudioCommandPalette(context, commands: commands)
/// ```
Future<void> showStudioCommandPalette(
  BuildContext context, {
  required List<StudioCommand> commands,
  String? hint,
  StudioStyle? style,
}) {
  final theme = StudioTheme.of(context);
  final dressed = studioRouteTheme(context);
  return showRawCommandPalette(
    context: context,
    barrierColor: theme.colors.scrim,
    palette: (run) => StudioCommandPalette(
      commands: commands,
      hint: hint,
      autofocus: true,
      style: style,
    )._body(run),
    // The theme round the button that opens it, as the look's dialogs take.
    surfaceBuilder: (context, palette) => dressed(
      Padding(
        padding: const EdgeInsets.all(StudioSpacing.regular),
        child: Builder(builder: (context) => _panel(context, style, palette)),
      ),
    ),
  ).then((_) {});
}
