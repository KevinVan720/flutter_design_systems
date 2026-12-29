# Over the page

## `showOneDialog`

Opens a dialog and waits for its answer.

`showOneDialog<T>(…)` gives `Future<T?>`: Opens the `OneDialog` that `builder` builds over a dimmed page, and gives what it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`
- `Rect? from`

## `OneActionSheet`

A few things to do with one thing.

`OneActionSheet(…)`

- `required List<OneSheetAction> actions`: The choices.
- `required VoidCallback onCancel`: Closes it without a choice.
- `Widget? title`: What the choices are about.
- `Widget? message`: More about it.
- `Widget? cancelLabel`: The words on Cancel; the reader's language's when null.

## `OneSideSheet`

A sheet as tall as the window at its side.

`OneSideSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it stands at.
- `required Widget child`: What it holds.

## `OneContextMenu`

Commands on a right click or a long press.

`OneContextMenu(…)`

- `required List<RawMenuEntry> entries`: The menu's rows.
- `String? semanticLabel`: The menu's name for a screen reader.
- `required Widget child`: What it is for.

## Its pieces

`OneSheetAction(label, …)`

- `String label`: Its words.
- `required VoidCallback? onPressed`: What it does, once the sheet has closed; null turns it off.
- `Widget? icon`: An icon before its words.
- `bool isDestructiveAction = false`: Whether it destroys something: its words are red.
