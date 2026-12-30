# Colours, text styles, distances, icons

`theme` is `HologramTheme.of(context)`.

## `HologramTextTheme`: `theme.textTheme.secondary`

- `typeface`: The font of all styles.
- `display`: The largest text, as on a launch screen: 34.
- `headline`: The title of a page on a large screen: 26.
- `title`: The title of a page, a dialog or a card: 20.
- `heading`: The heading of a section, or the first line of a row: 16.
- `body`: Text to read: 15.
- `bodyStrong`: Text to read, in semibold: 15.
- `secondary`: The second line of a row, or a description: 13.5.
- `label`: The label of a button, a tab or a field: 14.
- `labelSmall`: The label of a chip or a badge: 12.5.
- `caption`: A hint, a time or a counter: 12.
- `figure`: A large number, as in a statistic, with all digits of equal width: 32.

## `HologramColors`: `theme.colors.inkMuted`

- `lightModeStyle`: How filled surfaces look in light mode.
- `brightness`: Light or dark.
- `room`: The background of all pages.
- `panel`: The background behind a menu, a dialog or a sheet, so that the page doesn't shine through.
- `light`: The accent colour.
- `core`: In dark mode the brightest colour, almost white.
- `ink`: Text and icons.
- `inkMuted`: Secondary text, as the second line of a row.
- `inkFaint`: The faintest text, as a hint or a disabled label.
- `onSolid`: Text and icons on a filled surface in light mode.
- `info`: The colour for information: the accent colour, or a blue when that is close to a status colour.
- `success`: The colour for success.
- `warning`: The colour for a warning.
- `danger`: The colour for an error or an action that destroys something.
- `infoCore`: What `core` is for `info`.
- `successCore`: What `core` is for `success`.
- `warningCore`: What `core` is for `warning`.
- `dangerCore`: What `core` is for `danger`.
- `isDark`: Whether these are the colours of dark mode.
- `rule`: The thin line between rows.
- `inkInLightMode`: Whether filled surfaces are dark with white text, in light mode with `HologramLightModeStyle.ink`.

## `HologramTone`: `HologramTone.success`

- `info`: Information, in the accent colour.
- `success`: Success.
- `warning`: A warning.
- `danger`: An error, or an action that destroys something.
