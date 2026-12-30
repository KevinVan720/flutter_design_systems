# Marks and menus

## `ApplianceLamp`

A small lamp, lit or out, before the words it belongs to.

`ApplianceLamp(…)`

- `required bool lit`: Whether it is on.
- `double? size`: The diameter, or the height of a long one; null uses that of `style` and then that of the theme.
- `Color? color`: The colour; null uses the accent colour.

## `ApplianceContextMenu`

Commands on a right click or a long press.

`ApplianceContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order.
- `required Widget child`: The widget that the menu is for.
- `String? semanticLabel`: The name for a screen reader.
