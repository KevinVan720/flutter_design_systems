# Instruments

## `StreamlineReadout`

A value behind glass, its figures lit from behind: a time, a count.

`StreamlineReadout(…)`

- `required Widget child`: The value shown, usually a `Text`.
- `bool lit = true`: Whether the lamp behind the dial is on: off, the figures are dim (as a stopped clock's).
- `EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(20, 12, 20, 12)`: The room between the glass's edge and `child`.

## `StreamlineSocket`

A small seat holding an icon, before a row.

`StreamlineSocket(icon, …)`

- `Widget icon`: The icon, usually a `StreamlineIcon`.
- `Color? color`: The icon's colour; the ink when null.

## `StreamlineIcon`

An icon in even strokes with round ends.

`StreamlineIcon(icon, …)`

- `StreamlineIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in a `StreamlineApp`, it does).

## Its pieces

`StreamlineIconData(path, …)`

- `String path`: SVG path data on a 24 by 24 grid.
- `bool directional = false`: Whether it points along the reading direction and so mirrors right to left.
