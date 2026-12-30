# Drawn by hand

## `SketchIcon`

An icon drawn in pencil.

`SketchIcon(icon, …)`

- `IconData? icon`: The icon to display.
- `double? size`: The size of the icon in logical pixels.
- `Color? color`: The color to use when drawing the icon.
- `String? semanticLabel`: Semantic label for the icon.
- `TextDirection? textDirection`: The text direction to use for rendering the icon.
- `bool? applyTextScaling`: Whether to scale the size of this widget using the ambient `MediaQuery`'s `TextScaler`.

## `SketchFrame`

A pencil frame round something of your own.

`SketchFrame(…)`

- `required SketchDecoration decoration`: What to draw.
- `Widget? child`: What stands inside.
- `Color? foreground`: The colour of the words that `builder` builds.
- `Widget Function(BuildContext, Color)? builder`: Builds what stands inside, in place of `child`, with the `foreground` of the moment: where the fill goes from light to dark it changes on the way, when both colours can be read, not before.
- `int? seed`: The seed its lines are drawn from; its own when null.
- `({double dampingRatio, double stiffness})? spring`: The spring a change of `decoration` runs on; `SketchMotion.state` when null.

## `SketchDecoration`

What a SketchFrame draws: its paper, its line, its hatching.

`SketchDecoration(…)`

- `Color? fill`: The paper inside the line.
- `Color? edge`: The line's colour; null draws no line.
- `double stroke = 1.5`: The line's width.
- `double emphasis = 0`: How much of the second pass shows, 0 to 1.
- `Color? emphasisColor`: The second pass's colour: a second pencil over the line (the keyboard's focus on a field in error, the accent over the danger line).
- `Color? overlay`: An overlay over the fill: a pointer's, a finger's.
- `Color? hatch`: The hatching's colour; null hatches nothing.
- `double? hatchBand`: The width of the hatched band at the inline start; null hatches the whole shape.
- `Color? focus`: The focus hatch's colour, sparse strokes on the falling diagonal inside the line, under the part's own mark (a tick, a dot); null draws none.
- `bool round = false`: Whether the shape is a circle or a pill: its line runs on the shape, varying in weight.
- `BorderRadiusGeometry radii = BorderRadiusDirectional.zero`: The corners' radii for a square-cornered part; any above 0 draws the line as a loop round the rounded box.
- `double wobbleScale = 1`: The wobble's share of the look's most, for a big frame (1.1 for a card or a dialog); still at most 4% of its short side.
- `ShapeBorder? shape`: The outline the line follows in place of the box (a style's shape): drawn by hand along its path, the paper inside it.
- `List<BoxShadow>? shadows`: Shadows under the paper, each cast by the outline.
- `SketchShadow? drawnShadow`: The outline drawn again under the paper, offset, filled or hatched: a raised part's shadow (`SketchThemeData.shadow`); null draws none.

## `SketchHatch`

How hatching fills a patch.

`SketchHatch(…)`

- `SketchHatchPattern pattern = SketchHatchPattern.hachure`: The strokes the patch is filled with.
- `double spacing = 1`: How far apart the strokes stand, a share of each patch's own gap (3.6 on a tag's band, 3 on a progress bar's value): 2 twice as far.
- `double angle = 45`: The angle the strokes rise at, in degrees from the inline axis: 45 the look's, 90 upright, 0 along the line.
- `double weight = 1`: The strokes' width, a share of each patch's own (1.1 on a tag's band).

## `SketchRule`

One pencil line along a side.

`SketchRule(…)`

- `required Color color`: The line's colour.
- `AxisDirection side = AxisDirection.down`: Which side it runs along: down is the foot, right the end in LTR (mirrored in RTL), left the start.
- `double width = 1.2`: Its width.
- `int? seed`: The seed it is drawn from.
- `Widget? child`: What it runs along.

## Its pieces

`SketchHatchPattern`: `hachure`, `crossHatch`, `zigzag`, `dots`, `dashed`, `solid`

`SketchShadow(…)`

- `Offset offset = const Offset(4, 4)`: How far the shadow falls: `Offset.dx` toward the inline end, `Offset.dy` down.
- `SketchHatch? hatch`: The hatching that fills it; null fills it solid.
- `Color? color`: Its colour; null takes the part's line.
