# Over the page

## `showBrutalDialog`

Shows a dialog and gives back its answer.

`showBrutalDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog (usually a `BrutalDialog`) over a scrim, in the middle of the screen, on ui_core's `RawModalDialogRoute`: it arrives on a spring, sliding up out of its shadow's direction and fading in, quickly (a fade alone under Reduce Motion).

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`

## `BrutalDialogAction`

A cell at the foot of a BrutalDialog.

`BrutalDialogAction(…)`

- `required Widget label`: What it says.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool isDefaultAction = false`: Whether it is the dialog's main action: its cell is filled with the signal colour (the danger colour when `isDestructiveAction`).
- `bool isDestructiveAction = false`: Whether it destroys something.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `BrutalSheet`

The sheet that showBrutalSheet raises: a title, its content, its foot.

`BrutalSheet(…)`

- `Widget? title`: Its title, a header.
- `VoidCallback? onClose`: What its close cell does; null draws no close.
- `String? closeLabel`: The close cell's name; null takes ui_core's ("Close").
- `ScrollController? controller`: The body's scroll controller (a presenter's, which a drag on the body moves); null: the sheet route's, when it stands in one.
- `Widget? child`: The body as one widget; not with `slivers`.
- `List<Widget>? slivers`: The body as slivers; not with `child`.
- `List<Widget> footer = const []`: What stands at its foot, under the body, one under the other.

## `BrutalContextMenu`

Commands on a right click or a long press.

`BrutalContextMenu(…)`

- `required List<BrutalMenuItem> items`: The commands, top to bottom.
- `required Widget child`: What it is the menu of.
- `String? semanticLabel`: What a screen reader calls the menu.

## Its pieces

`BrutalMenuItem(…)`

- `required Widget label`: The text.
- `required VoidCallback? onPressed`: What choosing it does; null disables it.
- `Widget? icon`: A glyph before the text.
- `bool? checked`: Whether it is the choice in force, in a menu, a context menu or a menu bar: its text bold with a square mark at the row's end, as a select's chosen item, and a screen reader says so.
- `String? shortcut`: The keys that run it, shown at the row's end as written (`⌘S`); see `activator`.
- `MenuSerializableShortcut? activator`: The shortcut that runs it, shown at the row's end in the platform's order and the reader's words when there is no `shortcut` (ui_core's `rawShortcutLabel`: `⌘S` on a Mac, `Ctrl+S` elsewhere).
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.
