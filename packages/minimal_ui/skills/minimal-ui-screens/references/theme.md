# Colours, text styles, distances, icons

`theme` is `context.minimalTheme`.

## `MinimalTextTheme`: `theme.text.body`

- `giant`: The largest number: a balance, the value of a statistic.
- `hero`: The headline of a landing page.
- `display`: The large title of a page.
- `h1`: The title of a page.
- `h2`: The title of a section.
- `h3`: The title of a card or a group of rows.
- `bodyLarge`: A first paragraph.
- `body`: Text to read, and the title of a row.
- `bodySmall`: Small text: a table's cells, the text in a field.
- `caption`: Supporting text: a caption, a row's second line.
- `label`: The header of a group, which components show in capitals.
- `mono`: Times, ids and code, in Geist Mono with digits of equal width.
- `figure`: A number that matters: a total, a count or a time.
- `control`: The label of a control.

## `MinimalColors`: `theme.colors.mutedForeground`

- `brightness`: Light or dark.
- `background`: The page background.
- `card`: The background of cards, sheets, menus and bars.
- `muted`: A quiet background: a table's header, a highlighted menu row, a flat card.
- `sunken`: A stronger one than `muted`: a code block, a disabled field.
- `surfaceInverse`: The background of a tooltip: the text colour.
- `border`: The thin lines between rows and round cards and fields.
- `borderStrong`: A stronger line, for one that must be seen.
- `input`: The border of a control that would otherwise not be seen: a checkbox, a radio or a switch that is off.
- `foreground`: Text and icons.
- `mutedForeground`: Supporting text and most icons: a row's second line, a caption.
- `textTertiary`: Faint text and icons: disabled text, a row's arrow.
- `textInverse`: Text on `surfaceInverse`.
- `primary`: The accent colour, for the main action and for what is on.
- `primaryForeground`: Text and icons on `primary`.
- `primarySubtle`: A light tint of the accent colour, behind a tag, a tinted card or a range of days.
- `primaryText`: The accent colour for text and thin icons, such as a link.
- `success`: The colour of success for icons, dots and bars; use `successText` for text.
- `onSuccess`: Text on `success`.
- `successSubtle`: A light tint of the colour of success, behind text.
- `successText`: The colour of success for text.
- `warning`: The colour of a warning for dots and bars; use `warningText` for text.
- `warningSubtle`: A light tint of the colour of a warning, behind text.
- `warningText`: The colour of a warning for text and thin icons.
- `destructive`: Red, for a destructive button and an error's border; use `destructiveText` for text.
- `destructiveForeground`: Text on `destructive`.
- `destructiveSubtle`: A light tint of red, behind text.
- `destructiveText`: Red for text: an error, a destructive action in a menu.
- `info`: A colour for information in your own app; no component uses it.
- `overlay`: What covers the page behind a sheet or a dialog.
- `ring`: The focus ring.
- `selection`: The background of a selected row.

## `MinimalSpacing`: `MinimalSpacing.s16`

- `s2`: 2 px.
- `s4`: 4 px: between a label and its help text.
- `s8`: 8 px: between things in a row.
- `s12`: 12 px: between controls.
- `s16`: 16 px: between the rows of a form.
- `s20`: 20 px.
- `s24`: 24 px: between the sections of a page.
- `s32`: 32 px.
- `s40`: 40 px: below the last row of a page.
- `s48`: 48 px.
- `s64`: 64 px: around an empty page's message.

## `MinimalLayout`: `MinimalLayout.formWidth(context)`

- `compact`: Below this width the layout is a phone's.
- `expanded`: From this width the layout is a desktop's.
- `tapTargets`: The minimum tap targets: 40 for a finger and 24 for a pointer, at any density.
- `controlMax`: The widest a control gets that fills its column, such as an expanded button, from `compact` on.
- `isCompact(context)`: Whether the window is narrower than `compact`.
- `contentWidth(context)`: The widest a page's content gets: 840 from `expanded`, 680 from `compact`, and the whole width on a phone.
- `capControl(context, child)`: `child` at most `controlMax` wide, at the start; on a phone as wide as it is.
- `holdWidth(context, child)`: `child` at its own width, at the start, also in a column that stretches it.
- `formWidth(context)`: The widest a form or a settings page gets: 640 from `compact`, and the whole width on a phone.

## `MinimalFormat`: `MinimalFormat.money(context, 1250)`

- `money(context, minorUnits)`: An amount in `minorUnits`, such as cents or pence: `-€12.50` for -1250.
- `date(context, d)`: A date with its year: "28 Aug 2026".
- `dayMonth(context, d)`: A date without its year: "28 Aug".
- `weekday(context, d)`: The weekday: "Fri", or "Friday" when `short` is false.
- `time(context, d)`: The time on a 24-hour clock: "07:12".
- `time12(context, d)`: The time on a 12-hour clock: "9:41 AM".
- `clock(context, d)`: The time on a 24-hour clock: "07:12".
- `isoDate(d)`: A date that sorts as text: "2026-06-02".
- `stamp(context, d)`: A date and a 24-hour time: "28 Aug 07:12".
- `relative(context, d)`: A day in relation to `now`: "Today", "Yesterday", "In 2 days", and from a week on the date (`dayMonth`).

## `MinimalTone`: `MinimalTone.success`

- `neutral`: Nothing special: grey.
- `primary`: New or current: the accent colour.
- `success`: Good or done: green.
- `warning`: Something to watch: amber.
- `destructive`: Wrong or destructive: red.

## `MinimalTaskStatus`: `MinimalTaskStatus.active`

- `backlog`: Not planned yet.
- `todo`: Planned, but not started.
- `active`: Being worked on.
- `done`: Finished.
- `paused`: Started, then stopped for a while.
- `cancelled`: Given up.
