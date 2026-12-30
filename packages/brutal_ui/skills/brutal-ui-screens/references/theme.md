# Colours, text styles, distances, icons

`theme` is `BrutalTheme.of(context)`.

## `BrutalTextTheme`: `theme.textTheme.secondary`

- `display`: The largest text, as a number on a coloured card: 40, bold.
- `headline`: The title of a page: 28, bold.
- `title`: The title of a card, a dialog or a group: 20, bold.
- `body`: Text to read: 16.
- `label`: The label of a control or the title of a row: 16, semibold.
- `secondary`: Secondary text: 14.
- `caption`: Small headings and tags, shown in capitals: 12, bold.

## `BrutalColors`: `theme.colors.lead`

- `brightness`: Light or dark.
- `paper`: The background of a page.
- `surface`: A button, a field, or a card without a colour.
- `foreground`: Borders, shadows, text, and what is selected.
- `textMuted`: Secondary text, as the second line of a row or a help text.
- `disabled`: The border and the text of a disabled control.
- `signal`: The accent colour, for the main action.
- `onSignal`: Text and icons on `signal`.
- `danger`: The colour for errors and for actions that destroy something.
- `onDanger`: Text and icons on `danger`.
- `lead`: The colour of the most important card on a page, of a selected row, and of a range of days: lime by default.
- `blue`: Blue, for a card.
- `pink`: Pink, for a card.
- `violet`: Violet, for a card.
- `onBlock`: Text and icons on `lead`, `blue`, `pink`, `violet` and the other `blocks`.
- `scrim`: What covers the page behind a dialog or a sheet.
- `blocks`: The colours for cards and avatars, in their order: `lead`, `blue`, `pink` and `violet` unless others are given.
- `focusOnLight`: The colour of the keyboard focus on a light surface: `signal` by default, or in Brutalism's own colours a deeper orange that is easier to see on white.
- `focusOnDark`: The colour of the keyboard focus on a dark surface: `signal` by default.

## `BrutalSpacing`: `BrutalSpacing.regular`

- `grid`: The step that all distances are made of: 4.
- `tight`: Inside a control, as between an icon and its label: 4.
- `small`: Between a label and its field, or two lines that belong together: 8.
- `medium`: Inside a cell or between things in a row: 12.
- `regular`: Inside a card or a row, and at the sides of a page on a phone: 16.
- `large`: Between groups, and at the sides of a page on a tablet: 24.
- `extraLarge`: Between sections, and at the sides of a page on a desktop: 32.
- `huge`: Above the first heading of a page on a wide screen: 48.
- `pageMargin(width)`: The space at the sides of a page in a window of this `width`: 16 up to 600, 24 up to 1024, and 32 above.

## `BrutalTagTone`: `BrutalTagTone.strong`

- `plain`: Text on the surface, with a border.
- `strong`: Inverted: the background's colour on that of the text.
- `signal`: Black on the accent colour.
- `danger`: White on the danger colour, or black in dark mode.
