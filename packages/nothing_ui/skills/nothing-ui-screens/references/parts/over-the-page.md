# Over the page

## `showNothingDialog`

Opens a dialog and returns what it was closed with.

`showNothingDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `showNothingDatePicker`

Opens a dialog with a calendar and returns the chosen day.

`showNothingDatePicker(…)` gives `Future<DateTime?>`: Opens a dialog with a calendar, and returns the chosen day, or null.

- `required BuildContext context`
- `DateTime? initialDate`
- `required DateTime firstDate`
- `required DateTime lastDate`
- `DateTime? currentDate`
- `bool Function(DateTime)? selectableDayPredicate`
- `NothingStyle? calendarStyle`
- `String? semanticLabel`

## `NothingSheet`

A sheet at the bottom, with a title, its content and buttons.

`NothingSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button; null shows none.
- `ScrollController? scrollController`: The scroll controller of `child`, so that a drag moves the sheet when the content is at its top.
- `required Widget child`: What is on it.

## `NothingSideSheet`

A sheet at the side.

`NothingSideSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button; null shows none.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it is at.
- `required Widget child`: What is on it.

## `NothingContextMenu`

A menu that opens on a right click or a long press.

`NothingContextMenu(…)`

- `required List<RawMenuEntry> entries`: The entries of the menu.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What the menu is for.
