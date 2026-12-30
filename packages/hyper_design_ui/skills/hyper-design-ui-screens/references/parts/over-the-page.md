# Over the page

## `showHyperDialog`

Opens a dialog and returns what it was closed with.

`showHyperDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `HyperDialog`

A dialog with a title, a text and buttons.

`HyperDialog(…)`

- `required Widget title`: The title.
- `Widget? content`: The text or the form below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.
