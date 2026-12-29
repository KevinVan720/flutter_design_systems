# Marks and menus

## `ApplianceLamp`

A small lamp, lit or out, before the words it belongs to.

`ApplianceLamp(…)`

- `required bool lit`: Whether it is on.
- `double? size`: A round lamp's diameter, a long one's height: `style`'s size, else the theme's `ApplianceThemeData.lamp`, when null.
- `Color? color`: Its light, the theme's signal when null.

## `ApplianceContextMenu`

Commands on a right click or a long press.

`ApplianceContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows.
- `required Widget child`: What it is the menu of.
- `String? semanticLabel`: The menu's name for a screen reader.
