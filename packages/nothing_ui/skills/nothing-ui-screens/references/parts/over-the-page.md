# Over the page

## `showNothingDialog`

Opens a dialog and waits for its answer.

`showNothingDialog<T>(…)` gives `Future<T?>`: Opens the `NothingDialog` that `builder` builds over a dimmed page, and gives what it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `showNothingDatePicker`

Asks for one day in a dialog.

`showNothingDatePicker(…)` gives `Future<DateTime?>`: Asks for one day in a dialog: a band with the day in large letters over its month, and two buttons.

- `required BuildContext context`
- `DateTime? initialDate`
- `required DateTime firstDate`
- `required DateTime lastDate`
- `DateTime? currentDate`
- `bool Function(DateTime)? selectableDayPredicate`
- `NothingStyle? calendarStyle`
- `String? semanticLabel`

## `NothingSheet`

The panel of a bottom sheet: a title, its content, its buttons.

`NothingSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `ScrollController? scrollController`: Scrolls `child`, so that a drag moves the sheet once the content is at its top.
- `required Widget child`: What it holds.

## `NothingSideSheet`

The panel of a side sheet.

`NothingSideSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it stands at.
- `required Widget child`: What it holds.

## `NothingContextMenu`

Commands on a right click or a long press.

`NothingContextMenu(…)`

- `required List<RawMenuEntry> entries`: The menu's rows.
- `String? semanticLabel`: The menu's name for a screen reader.
- `required Widget child`: What it is for.
