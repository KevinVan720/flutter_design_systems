# Toolbar: `ExpressiveFloatingToolbar`

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [`ExpressiveButtonGroup`](button-group.md) for two to four buttons.
- [`ExpressiveMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ExpressiveAppBar`](app-bar.md) for the title and the actions of a page.

## How it is made

`ExpressiveFloatingToolbar(…)`

- `required List<Widget> children`: Bold, Italic and Underline toggles and Clear formatting, in reading order.
- `bool expanded = true`: Whether the toolbar is expanded: `leading` and `trailing` shown, or, with a FAB, the toolbar shown beside it.
- `Axis axis = Axis.horizontal`: Horizontal (a row, usually at the bottom) or vertical (a column at the side).
- `ExpressiveToolbarKind kind = ExpressiveToolbarKind.standard`: Standard or vibrant colours.
- `List<Widget> leading = const <Widget>[]`: Actions before `children`, shown only while `expanded` (no FAB).
- `List<Widget> trailing = const <Widget>[]`: Actions after `children`, shown only while `expanded` (no FAB).
- `Widget? floatingActionButton`: The FAB beside the toolbar: an `ExpressiveToolbarFab`.
- `ExpressiveToolbarFabPosition fabPosition = ExpressiveToolbarFabPosition.end`: Which end the FAB sits at.
- `ExpressiveToolbarScrollBehavior? scrollBehavior`: Moves the toolbar off the screen while content scrolls; see `ExpressiveToolbarScrollBehavior`.
- `ExpressiveElevationLevel? expandedElevation`: The shadow while expanded: level 0, or level 1 beside a FAB (`FloatingToolbarDefaults.ContainerExpandedElevation`WithFab``).
- `ExpressiveElevationLevel? collapsedElevation`: The shadow while collapsed: level 0 (`ContainerCollapsedElevation`WithFab``).
- `String? semanticLabel`: Names the toolbar for assistive technology.
- `String? expandActionLabel`: The custom accessibility action that expands a collapsed toolbar (Compose's `Strings.FloatingToolbarExpand`).
- `String? collapseActionLabel`: The custom accessibility action that collapses it.

## Its pieces

`ExpressiveElevationLevel`: `level0`, `level1`, `level2`, `level3`, `level4`, `level5`

`ExpressiveIconToggleButton(icon, …)`

- `Widget icon`: The glyph: one of `ExpressiveSymbols`; drawn filled when `value`.
- `required bool value`: Whether the button is on.
- `required ValueChanged<bool>? onChanged`: Told the new value on a tap; null disables the button.
- `ExpressiveIconButtonSize size = ExpressiveIconButtonSize.small`: The size: XS–XL.
- `ExpressiveIconButtonWidth width = ExpressiveIconButtonWidth.uniform`: Narrow, uniform or wide.
- `ExpressiveIconButtonShape shape = ExpressiveIconButtonShape.round`: Round or square corners at rest; each checks to the size's selected shape for it.
- `bool vibrant = true`: Standard and outlined only: the tokens' colours (Compose's `iconToggleButtonVibrantColors`, which its toggles' `shapes` overloads default to) or, false, the ambient icon colour.
- `String? semanticLabel`: What a screen reader says.
- `String? tooltip`: A tooltip message: what a screen reader calls the button when it has no `semanticLabel` (a `semanticLabel` names it alone, the tooltip not said after it).
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveIconToggleButton.filled(…)`: A filled icon toggle button (`FilledIconToggleButton`).

`ExpressiveIconToggleButton.filledTonal(…)`: A tonal icon toggle button (`FilledTonalIconToggleButton`).

`ExpressiveIconToggleButton.outlined(…)`: An outlined icon toggle button (`OutlinedIconToggleButton`).

`ExpressiveToolbarFabPosition`: `start`, `end`

`ExpressiveToolbarKind`: `standard`, `vibrant`

`ExpressiveToolbarScrollBehavior(…)`

- `AxisDirection exitDirection = AxisDirection.down`: Which edge a floating toolbar leaves by (Compose's `FloatingToolbarExitDirection`); a docked toolbar always leaves by the bottom.

Used with it: [`ExpressiveTextButton`](buttons.md).

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExpressiveFloatingToolbar(
        semanticLabel: 'Text formatting',
        children: [
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text('B', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            semanticLabel: 'Bold',
            value: bold,
            onChanged: (on) => setState(() => bold = on),
          ),
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text('I', style: TextStyle(fontStyle: FontStyle.italic)),
            ),
            semanticLabel: 'Italic',
            value: italic,
            onChanged: (on) => setState(() => italic = on),
          ),
          ExpressiveIconToggleButton(
            ExcludeSemantics(
              child: Text(
                'U',
                style: TextStyle(decoration: TextDecoration.underline),
              ),
            ),
            semanticLabel: 'Underline',
            value: underline,
            onChanged: (on) => setState(() => underline = on),
          ),
          ExpressiveTextButton(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}
```
