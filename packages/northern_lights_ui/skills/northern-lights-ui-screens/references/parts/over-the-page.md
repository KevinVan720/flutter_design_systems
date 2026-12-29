# Over the page

## `showAuroraDialog`

Opens a dialog and waits for its answer.

`showAuroraDialog<T>(…)` gives `Future<T?>`: Opens the `AuroraDialog` that `builder` builds over a dimmed page, and gives what it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `AuroraSheet`

The panel of a bottom sheet: a title, its content, its buttons.

`AuroraSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `ScrollController? scrollController`: Scrolls `child`, so that a drag moves the sheet once the content is at its top.
- `required Widget child`: What it holds.

## `AuroraSideSheet`

The panel of a side sheet.

`AuroraSideSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it stands at.
- `required Widget child`: What it holds.

## `AuroraContextMenu`

Commands on a right click or a long press.

`AuroraContextMenu(…)`

- `required List<RawMenuEntry> entries`: The menu's rows.
- `String? semanticLabel`: The menu's name for a screen reader.
- `required Widget child`: What it is for.
