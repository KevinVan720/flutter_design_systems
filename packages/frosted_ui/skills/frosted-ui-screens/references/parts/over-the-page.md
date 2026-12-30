# Over the page

## `FrostedSheet`

A sheet for a short form or a choice; it gives back what was chosen.

`FrostedSheet(…)`

- `required Widget title`: The title.
- `required List<Widget> children`: The content, in a column.
- `List<Widget> foot = const []`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge of the window: at the end, or at the start.
- `VoidCallback? onClose`: Called by the close button; null closes the sheet.

`FrostedSheet.showSide<T>(context, …)` gives `Future<T?>`: Shows a side sheet at `edge` over the whole app and completes with its result, or null when it is dismissed.

- `BuildContext context`
- `required String title`: The title.
- `required List<Widget> Function(BuildContext) builder`
- `List<Widget> Function(BuildContext)? foot`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge of the window: at the end, or at the start.
- `double width = FrostedChromeMetrics.sideSheetWidth`

`FrostedSheet.show<T>(context, …)` gives `Future<T?>`: Shows a sheet over the whole app and completes with its result, or null when it is dismissed.

- `BuildContext context`
- `required String title`: The title.
- `required List<Widget> Function(BuildContext) builder`
- `List<Widget> Function(BuildContext)? foot`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `bool close = true`

## `FrostedContextMenu`

Commands on a right click or a long press.

`FrostedContextMenu(…)`

- `required List<RawMenuEntry> items`: The items: actions, submenus and dividers.
- `required Widget child`: What opens the menu.
- `String? semanticLabel`: The name of the menu for a screen reader; null for none.

## `FrostedNudge`

One line of advice inside a pane, with a small button.

`FrostedNudge(text, …)`

- `Widget text`: The text.
- `Widget? icon`: The icon; null uses a clock, or a check mark with `ok`.
- `bool ok = false`: Whether it is good news, which makes it green.
- `Widget? action`: The button at the end.
