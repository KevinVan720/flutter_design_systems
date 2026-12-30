# Over the page

## `showFluent2Dialog`

Shows a dialog and gives back its answer.

`showFluent2Dialog<T>(context, …)` gives `Future<T?>`: Opens a `Fluent2Dialog` over the app and returns what it is closed with; null when the user closes it another way.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool isAlert = false`

## `showFluent2Sheet`

Shows a panel at the side of the window.

`showFluent2Sheet<T>(context, …)` gives `Future<T?>`: Opens a panel at the side of the window and returns what it is closed with; null when the user closes it another way.

- `BuildContext context`
- `required Widget Function(BuildContext, void Function()) builder`
- `RawSheetEdge edge = RawSheetEdge.end`
- `double width = Fluent2ChromeMetrics.drawerWidth`
