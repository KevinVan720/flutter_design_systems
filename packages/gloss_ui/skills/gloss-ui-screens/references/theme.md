# Colours, text styles, distances, icons

`theme` is `GlossTheme.of(context)`.

## `GlossTextTheme`: `theme.textTheme.secondary`

- `display`: The largest text on a screen: a recipe's name on its page.
- `headline`: A section's introduction or an object's name.
- `title`: The title of a bar, a dialog or a card.
- `body`: Text to read, and the text of a row.
- `label`: The text of buttons, tabs and other controls.
- `secondary`: Supporting text: a row's second line, a value, help under a field.
- `caption`: Section headers, tags and small counts.

## `GlossColors`: `theme.colors.textSecondary`

- `brightness`: Light or dark.
- `page`: The page background.
- `barTop`: The top of a navigation bar's surface.
- `barMiddle`: The middle of a navigation bar's surface.
- `barBottom`: The bottom of a navigation bar's surface.
- `barEdge`: The line between a bar and the page.
- `well`: The background of recessed surfaces: lists, fields and charts.
- `wellShade`: The shadow along the top of a recessed surface.
- `hairline`: The line between the rows of a list.
- `lip`: The light line along the bottom of a recessed surface and under a divider.
- `pearlTop`: The top of a plain (pearl) control.
- `pearlBottom`: The bottom of a plain (pearl) control.
- `pearlEdge`: The border of a plain (pearl) control.
- `jadeTop`: The top of a surface in the accent colour, jade by default.
- `jade`: The accent colour, at the middle of a filled surface.
- `jadeBottom`: The bottom of a surface in the accent colour.
- `jadeEdge`: The border of a surface in the accent colour.
- `jadeGlow`: The light at the bottom of a surface in the accent colour.
- `onJade`: Text and icons on the accent colour.
- `jadeText`: The accent colour for text and icons: a link, the selected row's icon, the current destination.
- `text`: Text and icons.
- `textSecondary`: Supporting text: a row's second line, a value, a caption.
- `textDisabled`: Text and icons of a disabled control.
- `danger`: Text and icons of a destructive action or an error.
- `dangerTop`: The top of a destructive button.
- `dangerFill`: The middle of a destructive button, behind its label.
- `dangerBottom`: The bottom of a destructive button.
- `dangerEdge`: The border of a destructive button.
- `onDanger`: Text on a destructive button.
- `focus`: The light on a focused control.
- `shadow`: The colour of shadows; each component sets how strong.
- `scrim`: What covers the page behind a dialog or a sheet.
- `letterpress`: The thin line that makes text look pressed in: light in light mode, dark in dark mode.
- `letterpressBelow`: Whether that line is below the text (light mode) or above it (dark mode).

## `GlossSpacing`: `GlossSpacing.large`

- `grid`: The grid that every gap and margin follows.
- `tight`: Inside a control: between an icon and its text.
- `small`: Between a label and its field, or the lines of one item.
- `medium`: A short gap in a row, and a button's padding above and below its text.
- `regular`: A row's inset, and the page margin on a phone.
- `large`: Between groups, and the page margin on a tablet.
- `extraLarge`: Between sections, and the page margin on a desktop.
- `huge`: Above a page's first heading on a wide screen.
- `pageMeasure`: The widest a `GlossScreen`'s content gets, inside its margins.
- `pageMargin(width)`: The page margin for a window `width` wide: 16 on a phone, 24 on a tablet, 32 on a desktop.
- `pageInset(width, extent)`: How far from the sides a page's content starts, in a space `extent` wide of a window `width` wide: the page margin, or more where `pageMeasure` leaves room.

## `GlossTagTone`: `GlossTagTone.success`

- `neutral`: Off-white: a plain fact.
- `accent`: The accent colour, pale: something good or chosen.
- `danger`: Pale red: something to watch.
- `success`: Pale green: something done or going well.
