# Over the page

## `showApplianceDialog`

Shows a dialog and gives back its answer.

`showApplianceDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog (usually an `ApplianceDialog`) over the dimmed housing, in the middle of the screen, on ui_core's `RawModalDialogRoute`: the lid rises a little on its spring (`ApplianceMotion.lid`) and comes to rest (under Reduce Motion it fades).

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`

## `showApplianceSheet`

Shows a sheet of its own making from the foot.

`showApplianceSheet<T>(…)` gives `Future<T?>`: Raises `builder`'s sheet (an `ApplianceSheet`) from the screen's foot on ui_core's `RawBottomSheetRoute`, sliding up its track on `ApplianceMotion.slide` (under Reduce Motion it fades).

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = true`
- `String? semanticLabel`
- `double? dialogFrom = 600`

## `ApplianceSheet`

The sheet itself: a title, its content, keys at its foot.

`ApplianceSheet(…)`

- `required Widget child`: Its content.
- `Widget? title`: Its name.
- `VoidCallback? onClose`: Closes it; null: no close key.
- `List<Widget> footer = const []`: Keys at its foot, the main one last.
