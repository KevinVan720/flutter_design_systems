# Over the page

## `showStudioDialog`

Opens a dialog and waits for its answer.

`showStudioDialog<T>(…)` gives `Future<T?>`: Shows a `StudioDialog` over the page and completes with the value it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `StudioSheet`

The plate of a bottom sheet.

`StudioSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title.
