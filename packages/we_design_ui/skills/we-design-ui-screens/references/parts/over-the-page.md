# Over the page

## `showWeDialog`

Opens a dialog and waits for its answer.

`showWeDialog<T>(…)` gives `Future<T?>`: Opens the `WeDialog` that `builder` builds over a dimmed page, and gives what it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `showWeActionSheet`

A few things to do with one thing, from the foot of a phone.

`showWeActionSheet(…)` gives `Future<void>`: Shows a `WeActionSheet` of `actions` at the window's foot, and in a wide window a menu where the reader pressed.

- `required BuildContext context`
- `required List<WeSheetAction> actions`
- `Widget? title`
- `Widget? message`
- `Widget? cancelLabel`
- `String? semanticLabel`

## `WeSheetAction`

One row of that sheet.

`WeSheetAction(label, …)`

- `String label`: Its words.
- `required VoidCallback? onPressed`: What it does, once the sheet has closed; null turns it off.
- `Widget? icon`: An icon before its words.
- `bool isDestructiveAction = false`: Whether it destroys something: its words are red.

## `showWeDatePicker`

Asks for a day.

`showWeDatePicker(…)` gives `Future<DateTime?>`: Asks for one day in a sheet with its month.

- `required BuildContext context`
- `DateTime? initialDate`
- `required DateTime firstDate`
- `required DateTime lastDate`
- `DateTime? currentDate`
- `bool Function(DateTime)? selectableDayPredicate`
- `Widget? title`
- `WeStyle? calendarStyle`
- `String? semanticLabel`

## `WeSideSheet`

A sheet as tall as the window at its side.

`WeSideSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a cross before the title when given.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it stands at.
- `bool flush = false`: Whether `child` reaches both sides, as rows do.
- `required Widget child`: What it holds.

## `WeContextMenu`

Commands on a right click or a long press.

`WeContextMenu(…)`

- `required List<RawMenuEntry> entries`: The menu's rows.
- `String? semanticLabel`: The menu's name for a screen reader.
- `required Widget child`: What it is for.
