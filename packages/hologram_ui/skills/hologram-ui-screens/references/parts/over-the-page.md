# Over the page

## `showHologramDialog`

Shows a dialog and gives back its answer.

`showHologramDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog over the page: the page dims under the room's dark, and the dialog builds up from its emitter line (a short crossfade under Reduce Motion).

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `HologramDialog`

The question, its words and its buttons.

`HologramDialog(…)`

- `required Widget title`: The title.
- `Widget? content`: The words under it.
- `List<Widget> actions = const []`: The actions, the main one last.
