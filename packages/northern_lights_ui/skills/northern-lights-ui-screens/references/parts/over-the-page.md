# Over the page

## `showAuroraDialog`

Opens a dialog and returns what it was closed with.

`showAuroraDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `AuroraSheet`

A sheet at the bottom, with a title and buttons.

`AuroraSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `ScrollController? scrollController`: Scrolls `child`, so that a drag moves the sheet once the content is at its top.
- `required Widget child`: What it holds.

## `AuroraSideSheet`

A sheet at the side.

`AuroraSideSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it stands at.
- `required Widget child`: What it holds.

## `AuroraContextMenu`

A menu that opens with a right click or a long press.

`AuroraContextMenu(…)`

- `required List<RawMenuEntry> entries`: The entries of the menu.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What the menu is for.
