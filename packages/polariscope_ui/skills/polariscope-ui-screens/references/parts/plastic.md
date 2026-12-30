# Plastic

## `PolariscopeBands`

How much colour a piece holds at rest, for one card or for the whole app.

`PolariscopeBands(…)`

- `double strength = 0.55`: How strong the colour is: 0 for none, 1 for the most words can stand on.
- `double cover = 0.6`: How much of a piece the colour covers: 0 is a narrow edge, 1 all of it.
- `double width = 1`: How wide the bands are, relative to Polariscope's own.
- `double colors = 1`: How many colours the bands run through, relative to Polariscope's own.
- `double shift = 1`: How far the bands shift as the pointer moves, the page scrolls or a window opens, relative to Polariscope's own.
- `double drift = 0`: How fast the bands wander by themselves, like oil on water: 0 is still, 1 takes about half a minute from one side to the other, each piece at its own pace.

## `PolariscopeEffects`

How strongly the material shows, also under a press.

`PolariscopeEffects(…)`

- `double orders = 2.4`: Fringe orders a full press produces: birefringence times thickness.
- `double press = 1.0`: The load a touch puts on a part, relative to Polariscope's own.
- `double silhouette = 1.0`: How strongly a part's moulded edge refracts a thin line, 0 to 1.
- `PolariscopeBands bands = const PolariscopeBands()`: The bands of colour each piece holds at rest.

## `PolariscopeDye`

A colour the clear plastic is dyed in, for an accent of your own.

`PolariscopeDye(color)`

- `Color color`: The resin's tint, or null for `clear`.

## `PolariscopeMergeScope`

Makes the parts in a card pieces of their own.

`PolariscopeMergeScope(…)`

- `required PolariscopeMerge merge`: How the parts below relate to the piece they lie in.
- `required Widget child`: The widget below this widget in the tree.

## `PolariscopeIcon`

An icon in thin even strokes.

`PolariscopeIcon(icon, …)`

- `PolariscopeIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in a `PolariscopeApp`, it does).

## Its pieces

`PolariscopeIconData(path, …)`

- `String path`: SVG path data on a 24 by 24 grid.
- `bool directional = false`: Whether it points along the reading direction and so mirrors right to left.

`PolariscopeMerge`: `merge`, `separate`
