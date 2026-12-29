# Over the page

## `BacklitDialog`

A question or a small form, shown with showBacklitDialog.

`BacklitDialog(…)`

- `required Widget title`: What it asks.
- `Widget? content`: What it says about it, or the form.
- `List<Widget> actions = const []`: Its buttons, the main one last.

## `BacklitContextMenu`

Commands on a right click or a long press.

`BacklitContextMenu(…)`

- `required List<RawMenuEntry> entries`: The menu's rows.
- `String? semanticLabel`: The menu's name for a screen reader.
- `required Widget child`: What it is for.
