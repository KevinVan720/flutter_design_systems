# Colours, text styles, distances, icons

`theme` is `context.minimalTheme`.

## `MinimalTextTheme`: `theme.text.body`

- `giant`: The largest figure: a KPI's value, a balance.
- `hero`: A landing's headline.
- `display`: A page's display title.
- `h1`: A page title.
- `h2`: A section title.
- `h3`: A card's or a row group's title.
- `bodyLarge`: A lead paragraph.
- `body`: The default text: a row's title, a paragraph.
- `bodySmall`: Dense text: a table cell, a field's value.
- `caption`: A caption or a row's meta, in the quiet text colour.
- `label`: The uppercase group-header register, in the quiet text colour: components print it upper-cased.
- `mono`: Stamps, ids and code: Geist Mono with tabular figures.
- `figure`: A figure that leads its line — a total, a count, a time: `h3`'s size and weight in Geist Mono with tabular figures.
- `control`: A control's label: 13/16 medium.

## `MinimalColors`: `theme.colors.mutedForeground`

- `brightness`: Which appearance these colours are for.
- `background`: The page background.
- `card`: Cards, sheets, menus and docked bars.
- `muted`: The quiet fill: table headers, the selected filter, a set pill.
- `sunken`: A well BELOW the background: code blocks, an inset input, an empty track.
- `surfaceInverse`: The text colour as a background: a snack bar, a tooltip, an inverted badge.
- `border`: The hairline every row, bar and container draws.
- `borderStrong`: A firmer hairline: a hovered field's border, a divider that must hold.
- `input`: The edge that makes an idle control findable: an unchecked box, a switch's off track.
- `foreground`: The text colour every title and value prints in.
- `mutedForeground`: The quiet text colour: a row's meta, a caption, an idle glyph.
- `textTertiary`: Faint text colour for decorative marks and secondary icons.
- `textInverse`: Colour on `surfaceInverse`.
- `primary`: The one colour spent on the thing to act on.
- `primaryForeground`: Text and glyphs on a `primary` fill, at AA contrast for a 13 px label.
- `primarySubtle`: The accent's quiet fill: a selected row, an accent tag.
- `primaryText`: The accent as TEXT or a thin glyph (a link, an accent tag, a selection check): `primary` itself wherever it clears AA on the background and on `primarySubtle`, another cut where it does not: deeper on a light background (ember's orange), lighter on a dark one (the standard indigo in dark mode).
- `success`: A status colour splits in two: the fill (`success`, `warning`, `destructive`) for dots, bars, heatmap cells and filled glyphs, and the text colour (`successText`, ...) for words and thin strokes, which clears AA on the background and on the tone's subtle fill in every preset.
- `onSuccess`: Text on a `success` fill: the text colour in light, where white on the green fails AA, and the dark background in dark.
- `successSubtle`: The success tone's quiet fill.
- `successText`: `success` as text: `Paid`, `+12%`, a kept count.
- `warning`: The warning tone's fill: a late dot, an in-progress ring.
- `warningSubtle`: The warning tone's quiet fill.
- `warningText`: `warning` as text or a thin glyph: `Late`, a due time, the in-progress ring.
- `destructive`: The danger tone's fill: the destructive button, an error dot.
- `destructiveForeground`: Text on a `destructive` fill (the destructive button's label).
- `destructiveSubtle`: The danger tone's quiet fill.
- `destructiveText`: `destructive` as text: an error line, a `Bug` label, a negative delta.
- `info`: An informational note or highlight an app wants to name for the job (a hint, a "new" marker): the accent's Colour, so a word in it clears AA on the background in every preset (ember's orange fill would not).
- `overlay`: The scrim under a sheet or a dialog.
- `ring`: The keyboard focus ring every focusable control draws.
- `selection`: A highlighted row: selected, or the current match.

## `MinimalSpacing`: `MinimalSpacing.s16`

- `s2`: 2 px: a hairline's space, a badge's offset.
- `s4`: 4 px: between a label and its help line.
- `s8`: 8 px: between related parts of a row.
- `s12`: 12 px: a card's tight padding, between stacked controls.
- `s16`: 16 px: a card's padding, between rows of a form.
- `s20`: 20 px.
- `s24`: 24 px: between sections of a page.
- `s32`: 32 px.
- `s40`: 40 px: space below a page's last row.
- `s48`: 48 px.
- `s64`: 64 px: an empty state's space.

## `MinimalLayout`: `MinimalLayout.formWidth(context)`

- `compact`: Below this width the layout is a phone's: one column, a tab bar.
- `expanded`: From this width the layout is a desktop's: a sidebar, the widest measure.
- `tapTargets`: Minimal's minimum tap targets, declared by `MinimalTheme` for the parts under it: 40 by 40 for a finger, 24 by 24 for a pointer (WCAG 2.5.8).
- `controlMax`: The widest a control that fills its column grows from `compact` up (an expanded button, a segmented control, a select): on a phone it spans the screen, on a tablet or a laptop it stops here, on its start.
- `isCompact(context)`: Whether the screen is narrower than `compact`.
- `contentWidth(context)`: The measure a page's content keeps at this screen's width: 840 px from `expanded`, 680 from `compact`, the whole width below.
- `capControl(context, child)`: `child` (a control that fills its column) held to `controlMax` on its start from `compact` up; itself below.
- `holdWidth(context, child)`: `child` (a control that keeps the width of what it shows: a button that does not expand) at that width on its start from `compact` up, whatever stretches it (a column's stretch); itself below, where a phone's column may stretch it.
- `formWidth(context)`: The measure a form or a settings page keeps: 640 px from `compact`, the whole width below.

## `MinimalFormat`: `MinimalFormat.money(context, 1250)`

- `money(context, minorUnits)`: Currency from MINOR units — cents, pence — so app data carries integers and never a float that drifts.
- `date(context, d)`: The full day: "28 Aug 2026".
- `dayMonth(context, d)`: The day without the year: "28 Aug", for anything inside the current season of use, where the year is noise.
- `weekday(context, d)`: "Fri", or "Friday" with `short: false`.
- `time(context, d)`: Formats a time on the 24-hour `clock`, for example `07:12`.
- `time12(context, d)`: The 12-hour clock: "9:41 AM".
- `clock(context, d)`: The 24-hour clock Minimal prints in mono: "07:00", "21:30", in the reader's digits (Arabic's "٢١:٣٠").
- `isoDate(d)`: The sortable day an audit trail or a property prints: "2026-06-02".
- `stamp(context, d)`: An activity row's timestamp: "28 Aug 07:12" — `dayMonth` with the day zero-padded so a mono column aligns, then the 24-hour `clock`.
- `relative(context, d)`: The human answer to "when": "Today", "Yesterday", "Tomorrow", "3 days ago", "In 2 days", and past a week the plain `dayMonth`.

## `MinimalTone`: `MinimalTone.success`

- `neutral`: Plain: no meaning beyond the text.
- `primary`: The primary: new, current, chosen.
- `success`: Done or healthy.
- `warning`: Needs a look.
- `destructive`: Failed or destructive.

## `MinimalTaskStatus`: `MinimalTaskStatus.active`

- `backlog`: Not yet planned.
- `todo`: Planned, not started.
- `active`: Being worked on.
- `done`: Finished.
- `paused`: Started, then put aside.
- `cancelled`: Dropped.
