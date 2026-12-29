# Drawn in pixels

## `PixelIcon`

A pixel icon, in whole steps of its size.

`PixelIcon(icon, …)`

- `PixelIconData icon`: The icon.
- `Color? color`: Its colour; the ambient `IconTheme`'s when null.
- `int scale = 1`: Art pixels a bit.
- `String? semanticLabel`: What a screen reader says; none when null.

## `PixelIconData`

A pixel icon of your own, from rows of # and dots.

`PixelIconData(name, rows, …)`

- `String name`: Its name.
- `List<String> rows`: Its rows, top to bottom.
- `bool directional = false`: Whether it points along the reading direction.

## `PixelText`

Text in the pixel typeface, kept on the grid where it moves or is scaled.

`PixelText(data, …)`

- `String data`: The words; null for `PixelText.rich`.
- `TextAlign? textAlign`: How lines align.
- `TextDirection? textDirection`: Its direction; the ambient one when null.
- `bool? softWrap`: Whether lines wrap.
- `TextOverflow? overflow`: What an overflow shows.
- `int? maxLines`: The most lines it takes.
- `String? semanticsLabel`: What a screen reader says in its place.
- `bool fit = false`: Whether the text keeps to one line by stepping down, a whole art pixel a font pixel at a time, until it fits the width it is given: a figure such as a timer at large text sizes.

`PixelText.rich(…)`: Sets `textSpan`. Also takes `InlineSpan textSpan`. Without `data`.

## `PixelGrid`

How large one pixel is, to size a drawing of your own.

`PixelGrid(…)`

- `double artPixel = PixelGrid.defaultArtPixel`: The art pixel asked for, in logical pixels.
- `required double devicePixelRatio`: The view's device pixels per logical pixel.

## `PixelPaint`

A drawing of your own in whole pixels.

`PixelPaint(…)`

- `PixelPainterCallback? painter`: Paints behind the child.
- `PixelPainterCallback? foregroundPainter`: Paints over the child.
- `(int, int)? size`: Its size in art pixels (width, height); null to take the child's.
- `(int, int)? minSize`: The least size in art pixels when it takes its child's.
- `Listenable? repaint`: Repaints when it notifies.
- `Widget? child`

## `PixelFrames`

Something of your own that moves in whole frames.

`PixelFrames(…)`

- `required bool value`: The end it travels to.
- `required int frames`: The frames of a whole travel.
- `required Widget Function(BuildContext, int) builder`: Builds the frame.
- `PixelMotion motion = PixelMotion.standard`: The motion it steps at.

## `PixelReveal`

Shows and hides something row by row.

`PixelReveal(…)`

- `required double fraction`: How much shows, 0 to 1.
- `Axis axis = Axis.vertical`: The direction it unrolls in.
- `Widget? child`

## Its pieces

`PixelCanvas(canvas, origin, grid, …)`

- `Canvas canvas`: The canvas painted on.
- `Offset origin`: The top left of art pixel (0, 0), on the art grid.
- `PixelGrid grid`: The art grid.
- `required int width`: The box's width in art pixels.
- `required int height`: The box's height in art pixels.
- `TextDirection textDirection = TextDirection.ltr`: The box's text direction: right to left mirrors start and end.
- `int gridX = 0`: The origin's column on the view's art grid, which keeps dither patterns in phase from box to box.
- `int gridY = 0`: The origin's row on the view's art grid.

`PixelMotion(…)`

- `double framesPerSecond = 12`: The frames a second.
