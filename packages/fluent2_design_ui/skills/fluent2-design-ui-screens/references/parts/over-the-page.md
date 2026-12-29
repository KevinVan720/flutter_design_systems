# Over the page

## `showFluent2Dialog`

Shows a dialog and gives back its answer.

`showFluent2Dialog<T>(context, …)` gives `Future<T?>`: Raises the `Fluent2Dialog` `builder` makes over the whole app; completes with what it pops with, null when the overlay is tapped or Escape pressed.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool isAlert = false`

## `showFluent2Sheet`

Shows a panel at the side of the window.

`showFluent2Sheet<T>(context, …)` gives `Future<T?>`: Raises the `Fluent2Sheet` `builder` makes at the window's `edge`, `width` wide (never closer than 56 to the far side), over the overlay, sliding in on ui_core's spring (settling in Fluent's `durationGentle`; a drag let go settles at its speed).

- `BuildContext context`
- `required Widget Function(BuildContext, void Function()) builder`
- `RawSheetEdge edge = RawSheetEdge.end`
- `double width = Fluent2ChromeMetrics.drawerWidth`
