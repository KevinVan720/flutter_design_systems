# Colours, text styles, distances, icons

`theme` is `KeycapTheme.of(context)`.

## `KeycapTextTheme`: `theme.textTheme.secondary`

- `typeface`: The font of all the styles.
- `display`: The largest text of a page, such as a name or a number: 28.
- `title`: The title of a page: 22.
- `heading`: The title in an app bar or on a panel: 17.
- `body`: Text to read: 16.
- `secondary`: Less important text, such as a subtitle or a help text: 14.
- `label`: The label of a button: 15.
- `legend`: The heading of a section: 12.
- `figure`: Numbers, times and dates in a column: 14.

## `KeycapColors`: `theme.colors.textMuted`

- `brightness`: Light or dark.
- `background`: The background of a page.
- `well`: The background of small recessed surfaces, such as fields and tracks.
- `wellPressed`: A row in a recessed area while it is pressed.
- `wellShade`: The shadow along the top of a recessed surface.
- `wellLip`: The light along the bottom of a recessed surface.
- `page`: The background of light cards, such as a card, a table or a group of rows.
- `pagePressed`: A row on a light card while it is pressed.
- `pageSelected`: A row on a light card while it is selected.
- `panel`: The background of a dialog, a sheet or a menu.
- `alpha`: Most buttons.
- `modifier`: Less important buttons, and what is selected or switched on.
- `accent`: The main button.
- `danger`: A button that destroys something.
- `latchedLegend`: The label of a button that is switched on.
- `text`: Text and icons.
- `textMuted`: The colour of secondary text, such as the second line of a row.
- `textDisabled`: Text and icons of a disabled component.
- `accentText`: Text in the accent colour, such as a link.
- `dangerText`: Text about an error, or for an action that destroys something.
- `success`: Text and icons for something that is done or going well.
- `info`: Text and icons for information; `accentText` if you don't set it.
- `dangerOnKey`: The label of an `alpha` button that destroys something; `dangerText` if you don't set it.
- `textOutsideMonth`: The days of other months in a calendar; `textDisabled` if you don't set it.
- `hintOnKey`: The hint on a button for a date or a time while nothing is chosen; `textMuted` if you don't set it.
- `toastAction`: The button in a toast; the `accent` if you don't set it.
- `hairline`: The lines between rows.
- `edge`: The outline of recessed surfaces and of panels.
- `focus`: The light round a component with the keyboard focus.
- `shadow`: The shadow of what stands over the page, such as a menu.
- `backlight`: The light round the main button; transparent in light mode.
- `scrim`: The colour over a page behind a dialog or a sheet.
- `toast`: The background of a toast.
- `onToast`: The text of a toast.

## `KeycapSpacing`: `KeycapSpacing.large`

- `grid`: The step that the distances are made of.
- `hairline`: 2: only for a small correction, and not between two components.
- `tight`: 4.
- `small`: 8.
- `medium`: 12.
- `regular`: 16.
- `large`: 24.
- `extraLarge`: 32.
- `huge`: 48.
- `pageMargin(width)`: The margin of a page in a window of `width`: 16 below 600, 24 below 1024, otherwise 32.

## `KeycapTone`: `KeycapTone.success`

- `info`: Something to know.
- `success`: Done or in order.
- `warning`: Something to watch.
- `danger`: Something went wrong.
