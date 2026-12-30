# Over the page

## `showWeDialog`

Opens a dialog and waits for its answer.

`showWeDialog<T>(…)` gives `Future<T?>`: Opens the `WeDialog` that `builder` builds, and returns the value it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `showWeActionSheet`

A few things to do with one thing, from the foot of a phone.

`showWeActionSheet(…)` gives `Future<void>`: Opens a `WeActionSheet` with `actions`, or in a wide window a menu where the user pressed.

- `required BuildContext context`
- `required List<WeSheetAction> actions`
- `Widget? title`
- `Widget? message`
- `Widget? cancelLabel`
- `String? semanticLabel`

## `WeSheetAction`

One row of that sheet.

`WeSheetAction(label, …)`

- `String label`: The label.
- `required VoidCallback? onPressed`: Called when the action is pressed, after the sheet has closed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it deletes something.

## `showWeDatePicker`

Asks for a day.

`showWeDatePicker(…)` gives `Future<DateTime?>`: Opens a calendar in a sheet.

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

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, with the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `RawSheetEdge edge = RawSheetEdge.end`: The side of the window.
- `bool flush = false`: Whether `child` has no space at its sides, such as for rows.
- `required Widget child`: The content.

## `WeContextMenu`

Commands on a right click or a long press.

`WeContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: The widget that the menu is for.
