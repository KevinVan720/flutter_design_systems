# Light

## `AuroraEffects`

What the light does: how much of it, how deep, how high.

`AuroraEffects(…)`

- `double? light`: How bright the light is: 1 as the look was designed, 0 none.
- `double? reach`: How far colour reaches in from an edge that opens, under a pointer or round a busy part: 1 is up to 28 logical pixels, 0 only the edge itself.
- `double? rise`: How high the colours of a lit part rise from its lower edge, as a multiple of the look's own; 0 leaves the bright line.
- `double? falloff`: How colour falls off with its depth, as a power of what is left of it: 2 as the look was designed, 1 a wide soft haze, 4 a thin glow close to the edge.
- `double? drift`: How fast the colours of a running part move; 0 holds them still, and no frame is drawn for them.
- `double? curtain`: How high the curtain of light over a running panel hangs, as a multiple of the look's own; 0 leaves it out, and the colours rise from the edge.

## `AuroraLights`

The colours of the light; six sets come with the package.

`AuroraLights(…)`

- `required Color amber`: One of the eight.
- `required Color rose`: One of the eight.
- `required Color magenta`: One of the eight.
- `required Color violet`: One of the eight.
- `required Color blue`: One of the eight.
- `required Color sky`: One of the eight.
- `required Color teal`: One of the eight.
- `required Color green`: One of the eight.

`AuroraLights.from(…)`: Eight colours from `colors`, taken round again when there are fewer. Also takes `List<Color> colors`. Without `amber`, `rose`, `magenta`, `violet`, `blue`, `sky`, `teal`, `green`.

## `AuroraSurface`

Something of your own with light at its edge.

`AuroraSurface(…)`

- `required AuroraFace face`: How it looks in its `states`.
- `Set<WidgetState> states = const <WidgetState>{}`: Its states: hovered and pressed open its edge, and focused draws the line of keyboard focus, as `AuroraFace.line` does.
- `AuroraEffects? effects`: How much of its light shows; the theme's when null.
- `bool busy = false`: Whether work goes on in it: its light runs round its edge.
- `bool running = false`: Whether it stands for something that goes on (a running timer): its colours drift, slowly.
- `ValueListenable<Offset?>? caret`: Where a text caret stands, in the view's coordinates (`AuroraCaret` says it): the piece's flare stands under it.
- `double? seed`: Where along the edge its colours stand; by its place on the page when null.
- `Animation<double>? opacity`: The opacity of the box and its light, as a route opens; the child's is its own.
- `EdgeInsets overhang = EdgeInsets.zero`: How far the box is drawn past `child`, off the screen: a sheet's edge without its hairline and its corners.
- `Widget? child`: What stands on it.

## `AuroraIcon`

An icon in thin round lines.

`AuroraIcon(icon, …)`

- `AuroraIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double weight = 1.6`: How thick its lines are, in the 24 of its box.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Northern Lights' own theme, it does).

## Its pieces

`AuroraFace(…)`

- `required Color fill`: The grey.
- `double hairline = 0.055`: How much the 1 px line on its edge stands out from `fill`: lighter in the dark look, darker in the light one.
- `double radius = 19`: The corner radius; half the shorter side at most.
- `double opacity = 1`: The whole piece's opacity.
- `AuroraFlare? flare`: The light it is lit with, or null when it is grey.
- `double reach = 1`: How far the edge opens under a pointer and a press: 1 as a button does, 0 not at all.
- `double open = 0`: How far the whole edge is open, whatever happens: 0 for a piece at rest.
- `double line = 0`: The white line of keyboard focus, 0 to 1.
- `double lift = 0`: How far it stands over the page (a menu, a dialog, a toast), in logical pixels: the blur of its shadow.
- `AuroraLights? lights`: Its colours, in place of the theme's.
- `Color? edge`: The colour of the 1 px line while the piece is not lit, where a colour says something (what is wrong); null draws the `hairline`.
- `bool bare = false`: Whether its light lies on what is behind the piece, with no `fill` under it: words with a line of light, as a link's.
- `BorderSide? rim`: The line a style puts round the box, in place of the `hairline`.
- `List<BoxShadow>? shadows`: The shadows a style gives, in place of the one its `lift` has.

`AuroraIconData(path, …)`

- `String path`: The SVG path data.
- `bool directional = false`: Whether it points along the reading direction, and is mirrored from right to left.
- `bool filled = false`: Whether what the lines enclose is filled.
