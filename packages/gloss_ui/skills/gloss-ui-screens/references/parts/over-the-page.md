# Over the page

## `showGlossDialog`

Shows a dialog and gives back its answer.

`showGlossDialog<T>(…)` gives `Future<T?>`: Shows the dialog `builder` makes over a dimmed page: it rises from 96% of its size on Gloss's panel spring and fades in.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool isAlert = false`
- `bool? barrierDismissible`

## `GlossDialogAction`

A key at the foot of a GlossDialog.

`GlossDialogAction(…)`

- `required Widget label`: Its text.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `bool isDefaultAction = false`: Whether it is the dialog's one action: a gel key (ruby when `isDestructiveAction`).
- `bool isDestructiveAction = false`: Whether it destroys something.
