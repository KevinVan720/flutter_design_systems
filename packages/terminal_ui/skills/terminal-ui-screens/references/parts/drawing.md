# Drawing

## `TermBracketSet`

The brackets round buttons, boxes and chips, for the whole app.

`TermBracketSet(…)`

- `TermBrackets button = TermBrackets.square`: A button's, an icon button's, a split button's and a toggle group's.
- `TermBrackets checkbox = TermBrackets.square`: A checkbox's.
- `TermBrackets radio = TermBrackets.round`: A radio's.
- `TermBrackets chip = TermBrackets.round`: A chip's.
- `TermBrackets toggle = TermBrackets.square`: A switch's.
- `TermBrackets cell = TermBrackets.square`: The cells a control marks within it: a code field's characters, a calendar's days, a field's and a menu's ends.

## `TermSpinnerFrames`

The signs a wait runs through.

`TermSpinnerFrames(frames, …)`

- `List<String> frames`: The frames, in order; at least one.
- `Duration interval = const Duration(milliseconds: 80)`: How long each frame shows.

## `TermBarGlyphs`

What bars are drawn in.

`TermBarGlyphs(…)`

- `required String full`: A filled cell's glyph; null for the painted `blocks`.
- `required String empty`: A cell left's glyph; null for the painted `blocks`.
- `List<String> partials = const []`: The glyphs of a cell part filled, from least to most.

## `TermCrt`

A tube's glow and lines over the screen; off by itself.

`TermCrt(…)`

- `double glow = 0`: How strongly bright text and fills bleed light round them, 0 to 1.
- `double glowRadius = 3`: How far the glow reaches, in logical pixels.
- `double scanlines = 0`: How dark the lines across the screen are, 0 to 1.
- `double scanlinePitch = 3`: The lines' pitch, in logical pixels: one line every this many.
- `Color? tint`: The phosphor's colour: the screen turns to its shades, each colour as bright as it was; null keeps the app's colours.
- `double vignette = 0`: How much the corners fall into shade, 0 to 1.

## `TermPagePattern`

Bars printed across the page, under what stands on it; none by itself.

`TermPagePattern(…)`

- `required Color color`: The bars' colour, over the page's own ground.
- `double lines = 1`: How high a bar is, in lines of the grid.
- `double gap = 2`: The plain page between two bars, in lines of the grid; the page begins with it.

## `TermPageGround`

The page's ground with its bars, for a page of your own that is no screen or scaffold.

`TermPageGround(…)`

- `required Widget child`: What stands on the page.

## Its pieces

`TermBrackets.glyphs(open, close)`

- `String open`: The character set in the first cell, for a pair of `TermBrackets.glyphs`; null for a painted pair.
- `String close`: The character set in the last cell, for a pair of `TermBrackets.glyphs`; null for a painted pair.
