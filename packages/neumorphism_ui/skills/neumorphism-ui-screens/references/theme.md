# Colours, text styles, distances, icons

`theme` is `context.neumorphicTheme`.

## `NeumorphicTextTheme`: `theme.textTheme.body`

- `colors`: The text colours used by the scale.
- `desk`: Whether the display scale uses its desktop sizes.
- `typeface`: Families and scale shared by every text style.
- `micro`: Labels and axes, 12/16 at the default scale.
- `caption`: Supporting text, 14/20.
- `title`: Component headings, 16/22 bold.
- `body`: Reading text, 16/22.
- `value`: A number in a card, 20/26.
- `page`: The responsive page heading.
- `figure`: A prominent number, 48/52.

## `NeumorphicColors`: `theme.colors.pigment`

- `dark`: Whether these colours were designed for a dark appearance.
- `background`: The wall: the page's background, every surface's base.
- `surfaceStart`: A raised surface's two ends, on a 145 degree gradient from the light at the top start (the light's side lit), convex.
- `surfaceEnd`: A raised surface's two ends, on a 145 degree gradient from the light at the top start (the light's side lit), convex.
- `wellStart`: A pressed surface's two ends, the same gradient reversed: concave.
- `wellEnd`: A pressed surface's two ends, the same gradient reversed: concave.
- `highlight`: The light shadow, thrown toward the light, its softer form, and the dark shadow, thrown away from it: cards, cast objects, insets.
- `highlightSoft`: The light shadow, thrown toward the light, its softer form, and the dark shadow, thrown away from it: cards, cast objects, insets.
- `shadow`: The light shadow, thrown toward the light, its softer form, and the dark shadow, thrown away from it: cards, cast objects, insets.
- `shadowDeep`: The light shadow, thrown toward the light, its softer form, and the dark shadow, thrown away from it: cards, cast objects, insets.
- `shadowInset`: The light shadow, thrown toward the light, its softer form, and the dark shadow, thrown away from it: cards, cast objects, insets.
- `innerHighlight`: The 1 px inner catch-light and inner crease: in dark mode these do most of the edge's work.
- `crease`: The 1 px inner catch-light and inner crease: in dark mode these do most of the edge's work.
- `text`: Words: titles, secondary, captions.
- `textSecondary`: Words: titles, secondary, captions.
- `textTertiary`: Words: titles, secondary, captions.
- `quiet`: A mark with no text: a scale's small ticks, an empty slot.
- `edge`: An optional high-contrast outline, clear on every surface and well.
- `danger`: A failure's text and its glyph, and a destructive action's: a red that reads on the wall and on every surface and well, in light and dark mode.
- `barStart`: A chart's data bars, top to foot.
- `barEnd`: A chart's data bars, top to foot.
- `domeLight`: A glossy dome's three stops: dial, knobs, beads.
- `domeMid`: A glossy dome's three stops: dial, knobs, beads.
- `domeDark`: A glossy dome's three stops: dial, knobs, beads.
- `fluteHighlight`: A flute's two strokes, on the collar.
- `fluteShadow`: A flute's two strokes, on the collar.
- `art`: The illustration's own colours: the relief's lamplight, moon and stars.
- `toneLight`: The wall's own greys, for a drawing with no picture: light to dark, then the darkest detail.
- `toneMid`: The wall's own greys, for a drawing with no picture: light to dark, then the darkest detail.
- `toneDark`: The wall's own greys, for a drawing with no picture: light to dark, then the darkest detail.
- `toneDetail`: The wall's own greys, for a drawing with no picture: light to dark, then the darkest detail.
- `accent`: The accent fill for primary actions and app-defined controls.
- `onAccent`: Words and glyphs on `accent`.
- `accentText`: Accent text on the material's unfilled surfaces.
- `accentMark`: The accent where it is a mark of its own on the material, with no words on it: a chosen icon, a switch's slot, a slider's fill, a radio's dot, a dial's scale and point, a rating, a progress bar, a chart's series.
- `area`: A light tint on a line chart's area.

## `NeumorphicTone`: `NeumorphicTone.success`

- `info`: Neutral information or guidance.
- `success`: An operation completed successfully.
- `warning`: Something needs attention before proceeding.
- `danger`: An error or destructive consequence.
