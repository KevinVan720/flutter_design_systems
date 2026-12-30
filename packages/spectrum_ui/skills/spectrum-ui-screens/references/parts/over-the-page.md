# Over the page

## `showSpectrumAlert`

Asks a question that must be answered, true for the main button.

`showSpectrumAlert(…)` gives `Future<bool?>`: Opens an alert and returns true when its main button is pressed, false for another button, and null when the user closes it another way.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `String? semanticLabel`

## `SpectrumAlertDialog`

That question: two or three buttons, the main one last.

`SpectrumAlertDialog(…)`

- `required Widget title`: The title, usually a question.
- `required Widget content`: A text that says what happens then.
- `required String actionLabel`: The label of the main button.
- `String? cancelLabel`: The label of the button to cancel; null for none.
- `String? secondaryLabel`: The label of a third button; null for none.
- `VoidCallback? onSecondary`: Called when the third button is pressed, which also closes the alert.
- `SpectrumAlertVariant variant = SpectrumAlertVariant.confirmation`: The kind, which sets the icon and the colour of the main button.
- `SpectrumDialogSize size = SpectrumDialogSize.m`: The width.

## `showSpectrumDialog`

Opens a larger panel, such as a form.

`showSpectrumDialog<T>(…)` gives `Future<T?>`: Opens a dialog and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool barrierDismissible = false`
- `String? semanticLabel`

## `SpectrumSideSheet`

Details beside the work.

`SpectrumSideSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, with the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `RawSheetEdge edge = RawSheetEdge.end`: The side of the window.
- `required Widget child`: The content.

## `SpectrumContextMenu`

Commands on a right click or a long press.

`SpectrumContextMenu(…)`

- `required List<SpectrumMenuEntry> entries`: The rows, in order.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: The widget that the menu is for.

## Its pieces

`SpectrumAlertVariant`: `confirmation`, `information`, `destructive`, `warning`, `error`

`SpectrumDialogSize`: `s`, `m`, `l`, `xl`

`SpectrumMenuEntry(…)`

- `required String label`: The item's name: what the item builder paints when `labelWidget` is null, and what type-ahead matches.
- `String? description`: A second line below the label.
- `Widget? leading`: What the item builder paints before the label (an icon); null: none.
- `String? shortcut`: Its key, for the item builder to show ("Ctrl+S").
- `bool? checked`: Its check, for an item that toggles; null: none.
- `List<RawMenuEntry>? children`: Its submenu's items; null: it is a command.
- `bool isDestructiveAction = false`: Whether it destroys something (Delete, Remove): the design system paints it in its destructive tone, as Cupertino's context menu and dialog actions paint theirs.
- `VoidCallback? onPressed`: Runs it, after its menus closed.
- `bool closesMenu = true`: Whether the menu closes when it is pressed.

`SpectrumMenuEntry.header(…)`: A title above some actions. Without `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.

`SpectrumMenuEntry.divider(…)`: A line between two groups of actions. Without `label`, `description`, `leading`, `shortcut`, `checked`, `children`, `isDestructiveAction`, `onPressed`, `closesMenu`.
