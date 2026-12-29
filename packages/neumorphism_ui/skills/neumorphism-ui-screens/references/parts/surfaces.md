# Surfaces

## `NeumorphicSlab`

A slab raised out of the wall, for whatever you give it.

`NeumorphicSlab(…)`

- `required Widget child`: The content placed inside this component.
- `EdgeInsetsGeometry? padding`: The space inside the card: null is `inset`, 20 on a phone and 24 on a desktop.
- `NeumorphicMerge? merge`: Whether the slab, standing in another surface, is moulded from it as the look draws it (`NeumorphicMerge.merge`: a slab in a slab is a part, with no second big shadow) or moulded on its own (`NeumorphicMerge.separate`: a second slab); null leaves it to the nearest `NeumorphicMergeScope` and the theme's `NeumorphicThemeData.merges`.

## `NeumorphicWell`

A well pressed in: a chart's bed, a list of times.

`NeumorphicWell(…)`

- `required Widget child`: The content placed inside this component.
- `EdgeInsetsGeometry padding = const EdgeInsets.all(14)`: Space between the surface and its content, before any shape inset.
- `bool small = false`: A small well: a stat, a note, one line.
- `NeumorphicMerge? merge`: Whether the well, standing in another surface, is moulded from it as the look draws it (`NeumorphicMerge.merge`: a well in a well is its floor, one engraved edge; a well on a part a groove) or moulded on its own (`NeumorphicMerge.separate`: a second, full inset); null leaves it to the nearest `NeumorphicMergeScope` and the theme's `NeumorphicThemeData.merges`.

## `NeumorphicIconWell`

An icon in a small pressed round.

`NeumorphicIconWell(icon, …)`

- `Widget icon`: The glyph displayed with the content.
- `bool live = false`: Whether to emphasize the active state with the pigment colour.
- `double size = 44`: The square surface size in logical pixels.
- `bool square = false`: A square well on the control radius, for something like art: what's playing, a kind of file.

## Its pieces

`NeumorphicMerge`: `merge`, `separate`
