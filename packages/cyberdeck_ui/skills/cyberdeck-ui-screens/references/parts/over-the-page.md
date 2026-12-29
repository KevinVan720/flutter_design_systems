# Over the page

## `showCyberdeckDialog`

Shows a dialog and gives back its answer.

`showCyberdeckDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog over a veil, cut in over 140 ms (a fade under Reduce Motion).

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
