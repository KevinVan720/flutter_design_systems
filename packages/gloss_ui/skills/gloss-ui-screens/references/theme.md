# Colours, text styles, distances, icons

`theme` is `GlossTheme.of(context)`.

## `GlossTextTheme`: `theme.textTheme.secondary`

- `display`: The one big thing on a screen: a recipe's name on its page.
- `headline`: A page's object, a section's lead.
- `title`: Bars, dialogs, cards' names.
- `body`: Reading: steps, notes, a row's words.
- `label`: Controls' words: keys, tabs, rows' names.
- `secondary`: Supporting lines: a row's second line, a value, help under a field.
- `caption`: Section heads letterpressed on the page, tags, small counts.

## `GlossColors`: `theme.colors.textSecondary`

- `brightness`: Light or dark.
- `page`: The porcelain page: level, smooth, the background everything sits on.
- `barTop`: A chrome bar's glaze at its top edge.
- `barMiddle`: A chrome bar's glaze at its middle.
- `barBottom`: A chrome bar's glaze at its foot.
- `barEdge`: The line under a chrome bar where it meets the page.
- `well`: A well's base: where rows, fields and readings sit.
- `wellShade`: The shade a well's border casts on its base, from the light above.
- `hairline`: The engraved line between a well's rows.
- `lip`: The light caught along a sunken part's lower border, and under an engraved line.
- `pearlTop`: A pearl part's glaze at its top.
- `pearlBottom`: A pearl part's glaze at its foot.
- `pearlEdge`: The border round a pearl part.
- `jadeTop`: The jade gel at its top.
- `jade`: The jade gel at its middle, where a label sits: words on it are `onJade`, at 4.5:1 or more.
- `jadeBottom`: The jade gel at its foot.
- `jadeEdge`: The border round a jade part.
- `jadeGlow`: The light inside the jade gel, glowing up from its foot.
- `onJade`: Words and glyphs on jade.
- `jadeText`: Jade for text and icons on a well or the page: a selected row's icon, a link, the current destination.
- `text`: The colour of text and icons on the page and on wells.
- `textSecondary`: The colour of supporting text: a row's second line, a value, a caption.
- `textDisabled`: The colour of text and icons on a disabled part.
- `danger`: Words of what destroys or is wrong.
- `dangerTop`: The ruby gel of a destructive confirm, at its top.
- `dangerFill`: The ruby gel at its middle, where its label sits.
- `dangerBottom`: The ruby gel at its foot.
- `dangerEdge`: The border round the ruby gel.
- `onDanger`: Words on the ruby gel.
- `focus`: The tint used when a glazed part catches the light.
- `shadow`: The colour of every drop shadow (its strength is the part's).
- `scrim`: The page behind a dialog or a sheet.
- `letterpress`: The letterpress line: light under pressed words in light mode, dark over them in dark mode.
- `letterpressBelow`: Whether pressed words carry their line below (light mode) or above (dark mode).

## `GlossSpacing`: `GlossSpacing.large`

- `grid`: The grid every gap, inset and offset stands on.
- `tight`: Inside a control: an icon and its text.
- `small`: Between a label and its field, between lines of one item.
- `medium`: A short gap in a row; a key's space round its text, vertically.
- `regular`: A row's inset in its well, and the page margin on a phone.
- `large`: Between groups, and the page margin on a tablet.
- `extraLarge`: Between sections, and the page margin on a desktop.
- `huge`: Above a page's first heading on a wide screen.
- `pageMeasure`: The widest a page's words stand on a wide screen: a `GlossScreen`'s column, inside its margins.
- `pageMargin(width)`: The page margin for a window `width` wide: 16 on a phone, 24 on a tablet, 32 on a desktop.
- `pageInset(width, extent)`: How far in from its sides a page's words start in a space `extent` wide, in a window `width` wide: the page margin, or on a wide screen the space either side of `pageMeasure`, whichever is more.

## `GlossTagTone`: `GlossTagTone.success`

- `neutral`: Pearl, second text colour: a plain fact.
- `accent`: The palette's gel, pale: something good or chosen.
- `danger`: Pale ruby: something to watch.
- `success`: Pale jade: something done or well.
