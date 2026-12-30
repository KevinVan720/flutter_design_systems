# Marks

## `NothingIcon`

An icon in the look's weight.

`NothingIcon(icon, …)`

- `NothingIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double weight = 1.5`: How thick its lines are, in the 24 of its box; a Material Symbol keeps its own.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Nothing's own theme, it does).

## `NothingDotPicture`

A small picture made of dots, for an empty page.

`NothingDotPicture(rows, …)`

- `List<String> rows`: Its lines, from the top.
- `double dot = 5`: How wide a dot is.
- `double? gap`: The room between two dots; nearly half a dot when null.
- `Color? color`: The dots' colour; the ink of the words around it when null.
- `String? semanticLabel`: What it shows, for a screen reader; null for a picture beside words that say it.

## Its pieces

`NothingIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.

`NothingIconData.symbol(…)`: The path data of a Material Symbol, as its SVG file has it (a box 960 by 960 that ends at 0), filled.
