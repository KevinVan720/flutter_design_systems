# Over the page

## `showStudioDialog`

Opens a dialog and waits for its answer.

`showStudioDialog<T>(…)` gives `Future<T?>`: Raises `builder`'s dialog (a `StudioDialog`) over the page on ui_core's RawModalDialogRoute: the page dims and the module rises toward the light, from 96% of its size to its own, on a spring (`StudioMotion.overlay`); under Reduce Motion it fades.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `StudioSheet`

The plate of a bottom sheet.

`StudioSheet(…)`

- `required Widget child`: What it holds.
- `Widget? title`: What it is called.
