# Over the page

## `showPolariscopeDialog`

Opens a dialog and waits for its answer.

`showPolariscopeDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog over the page: the page dims and the plate is set down.

- `required BuildContext context`
- `required WidgetBuilder builder`
- `bool? barrierDismissible`
- `bool isAlert = false`
- `String? semanticLabel`

## `PolariscopeSheet`

The plate of a bottom sheet: a grip, a title, its content.

`PolariscopeSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The heading.
- `List<Widget> footer = const []`: Keys at the foot.
- `VoidCallback? onClose`: Closes the sheet: a close key in the heading when given.
- `ScrollController? scrollController`: The content's scroll controller, so a drag hands over to the sheet.

## `PolariscopeSideSheet`

The plate of a side sheet.

`PolariscopeSideSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The heading.
- `List<Widget> footer = const []`: Keys at the foot.
- `VoidCallback? onClose`: Closes the sheet: a close key in the heading when given.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge it stands at.

## `PolariscopeContextMenu`

Commands on a right click or a long press.

`PolariscopeContextMenu(…)`

- `required List<PolariscopeMenuEntry> entries`: The items.
- `required Widget child`: What opens the menu.
- `String? semanticLabel`: What a screen reader calls the menu.

## Its pieces

`PolariscopeMenuEntry(…)`

- `required String label`: Its words.
- `Widget? labelWidget`: What it draws in place of `label`, which stays its name; null: `label`.
- `VoidCallback? onPressed`: What it does; null with no `children` disables it.
- `List<PolariscopeMenuEntry>? children`: Its submenu.
- `Widget? icon`: An icon before the words.
- `bool? checked`: Whether it is the choice in force: a check at its end, and a screen reader says so.
- `String? shortcut`: The keys that do it too, as words (`Ctrl+S`).
- `bool isDestructiveAction = false`: Whether it destroys something.

`PolariscopeMenuEntry.divider(…)`: A line between groups of items. Without `label`, `labelWidget`, `onPressed`, `children`, `icon`, `checked`, `shortcut`, `isDestructiveAction`.
