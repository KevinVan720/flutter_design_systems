# Colours, text styles, distances, icons

`theme` is `HologramTheme.of(context)`.

## `HologramTextTheme`: `theme.textTheme.secondary`

- `typeface`: The face every style is set in.
- `display`: The largest words: a launch screen, an empty state's figure.
- `headline`: A page's name at the top of a large screen.
- `title`: A page's, a dialog's or a card's title.
- `heading`: A section's name, a row's first line.
- `body`: Reading text.
- `bodyStrong`: Reading text, emphasised.
- `secondary`: A row's second line, a description.
- `label`: A control's words: a button, a tab, a field's label.
- `labelSmall`: A chip's, a badge's words.
- `caption`: A hint, a timestamp, a counter.
- `figure`: A number shown large: a stat, a timer.

## `HologramColors`: `theme.colors.inkMuted`

- `lightModeStyle`: How dense light is drawn in light mode; dark mode ignores it.
- `brightness`: Light or dark.
- `room`: The room: the ground under every page.
- `panel`: What a raised surface blanks the projection behind it with: a menu, a dialog or a sheet stands on it so the page does not show through.
- `light`: The light.
- `core`: In dark mode the light's hot core, where light piles up; in light mode its vivid body: dense light (the primary, a checked box, a switch's track), and the tint of a plane's film and its halo.
- `ink`: Words and glyphs.
- `inkMuted`: Secondary words: a row's second line, a label.
- `inkFaint`: The least words: a hint, a caption, a turned-off label.
- `onSolid`: Words and marks on dense light in light mode, dark on its vivid body (in dark mode, `ink`).
- `info`: Information: the palette's own light.
- `success`: Success.
- `warning`: Warning.
- `danger`: Danger: an error, a destructive action.
- `infoCore`: `info`'s core.
- `successCore`: `success`'s core.
- `warningCore`: `warning`'s core.
- `dangerCore`: `danger`'s core.
- `isDark`: Whether this is the dark palette.
- `rule`: A thin rule between rows.
- `inkInLightMode`: Whether dense light is drawn in light mode in the deep ink of `light`, with `onSolid` words on it (`HologramLightModeStyle.ink`).

## `HologramTone`: `HologramTone.success`

- `info`: Information, in the palette's own light.
- `success`: Success.
- `warning`: Warning.
- `danger`: Danger.
