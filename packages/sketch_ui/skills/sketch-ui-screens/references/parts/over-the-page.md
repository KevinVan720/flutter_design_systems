# Over the page

## `showSketchDialog`

Opens a dialog and waits for its answer.

`showSketchDialog<T>(…)` gives `Future<T?>`: Lays `builder`'s dialog over the page on the app's root navigator: the page dims, the paper settles onto it, and Escape or a tap on the dim (unless `barrierDismissible` is false) closes it.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `SketchSheet`

A sheet with a title, a close key and a foot, for a short form.

`SketchSheet(…)`

- `required Widget child`: What the sheet holds.
- `Widget? title`: Its name, in the hand on one line (a `Text` takes the title style).
- `VoidCallback? onClose`: Called by its close key; shows one when given.
- `List<Widget> footer = const []`: Keys at its foot, sharing the row.

## `SketchContextMenu`

Commands on a right click or a long press.

`SketchContextMenu(…)`

- `required List<SketchMenuItem> items`: What it holds.
- `required Widget child`: What it is the menu of.
- `String? semanticLabel`: What a screen reader calls the menu.
- `String? regionLabel`: What a screen reader calls the region the menu opens over, for a `child` of several parts each heard inside it; null: the words of the parts in it.
- `bool mergeSemantics = false`: Whether `child` and the menu's "Show menu" are heard as one node, the child's words and actions with the menu's: for a child that is one thing (a message, a file's tile).

## Its pieces

`SketchMenuItem(…)`

- `required String label`: Its text.
- `required VoidCallback? onPressed`: What it does; null shows it off.
- `Widget? icon`: Its glyph, before the text.
- `bool? checked`: Whether it is the choice in force: a tick at its end, and a screen reader says so.
- `String? shortcut`: Its keys, as the reader's keyboard writes them (⌘D), after the text.
- `bool isDestructiveAction = false`: Whether it destroys something: its text in the danger colour.
