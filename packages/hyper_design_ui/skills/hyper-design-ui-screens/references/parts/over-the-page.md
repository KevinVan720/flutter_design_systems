# Over the page

## `showHyperDialog`

Shows a dialog and gives back its answer.

`showHyperDialog<T>(…)` gives `Future<T?>`: Opens the `HyperDialog` that `builder` builds over a dimmed page, and gives what it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `HyperDialog`

The question, its words and its buttons.

`HyperDialog(…)`

- `required Widget title`: What it asks.
- `Widget? content`: What it says about it, or the form.
- `List<Widget> actions = const []`: Its buttons, the main one last.
