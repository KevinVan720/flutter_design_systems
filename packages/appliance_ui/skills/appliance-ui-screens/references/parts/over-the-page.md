# Over the page

## `showApplianceDialog`

Shows a dialog and gives back its answer.

`showApplianceDialog<T>(…)` gives `Future<T?>`: Shows a dialog in the middle of the screen, over a darker page.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `showApplianceSheet`

Shows a sheet of its own making from the foot.

`showApplianceSheet<T>(…)` gives `Future<T?>`: Shows a sheet from the bottom of the screen, or in the middle of a window at least `dialogFrom` wide; null keeps it at the bottom.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `String? semanticLabel`
- `double? dialogFrom = 600`

## `ApplianceSheet`

The sheet itself: a title, its content, keys at its foot.

`ApplianceSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title: a `Text` or any widget.
- `VoidCallback? onClose`: Called by the close button; null shows no close button.
- `List<Widget> footer = const []`: The buttons at the bottom, the main one last.
