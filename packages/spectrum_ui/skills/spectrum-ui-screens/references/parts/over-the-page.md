# Over the page

## `showSpectrumAlert`

Asks a question that must be answered, true for the main button.

`showSpectrumAlert(…)` gives `Future<bool?>`: Opens the `SpectrumAlertDialog` that `builder` builds: true once its main button is pressed, false for another, null where the reader went back.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `String? semanticLabel`

## `SpectrumAlertDialog`

That question: two or three buttons, the main one last.

`SpectrumAlertDialog(…)`

- `required Widget title`: What it asks.
- `required Widget content`: What follows from it.
- `required String actionLabel`: The words of the main button.
- `String? cancelLabel`: The words of the button that changes nothing; none when null.
- `String? secondaryLabel`: The words of another way out; none when null.
- `VoidCallback? onSecondary`: Called by that one, after the alert has closed.
- `SpectrumAlertVariant variant = SpectrumAlertVariant.confirmation`: What it is about.
- `SpectrumDialogSize size = SpectrumDialogSize.m`: How wide it is.

## `showSpectrumDialog`

Opens a larger panel, such as a form.

`showSpectrumDialog<T>(…)` gives `Future<T?>`: Opens the `SpectrumDialog` that `builder` builds over a darkened page, and gives what it is closed with.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = false`
- `String? semanticLabel`

## `SpectrumSideSheet`

Details beside the work.

`SpectrumSideSheet(…)`

- `Widget? title`: Its heading.
- `List<Widget> actions = const []`: The buttons at its foot, the main one last.
- `VoidCallback? onClose`: Closes it: a button beside the title when given.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it stands at.
- `required Widget child`: What it holds.

## `SpectrumContextMenu`

Commands on a right click or a long press.

`SpectrumContextMenu(…)`

- `required List<SpectrumMenuEntry> entries`: The menu's rows.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What it is for.

## Its pieces

`SpectrumAlertVariant`: `confirmation`, `information`, `destructive`, `warning`, `error`

`SpectrumDialogSize`: `s`, `m`, `l`, `xl`

`SpectrumMenuEntry(…)`

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `String? description`: A line under the label that says more.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `bool closesMenu = true`: Whether the menu closes as the action is chosen.

`SpectrumMenuEntry.header(…)`: The name of the actions under it. Without `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumMenuEntry.divider(…)`: A line between two groups of actions. Without `label`, `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.
