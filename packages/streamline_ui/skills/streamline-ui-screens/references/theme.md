# Colours, text styles, distances, icons

`theme` is `StreamlineTheme.of(context)`.

## `StreamlineTextTheme`: `theme.textTheme.body`

- `display`: Hero numbers and page names, in capitals.
- `title`: Screen and dialog titles.
- `heading`: Section headings.
- `body`: Running text.
- `label`: Field labels, list rows, menu rows.
- `small`: Help, captions and secondary text.
- `overline`: Small headings over a group, in capitals.
- `legend`: The words on keys, in capitals.
- `capitals`: Whether `legend`, `overline` and `display` words print in capitals.

## `StreamlineColors`: `theme.colors.inkSoft`

- `brightness`: Light or dark.
- `page`: The page: enamel on pressed steel.
- `enamel`: Cards, panels, bars and sheets.
- `well`: The dark gap a part is set in, and the floor of slots and wells.
- `slot`: Dark glass and slots cut in the enamel.
- `dial`: The dial a field's words are printed on, behind its glass.
- `ink`: Text.
- `inkSoft`: Secondary text.
- `engraved`: Legends engraved in chrome.
- `accent`: The one colour for on and chosen: cherry in light mode, orange in dark mode.
- `onAccent`: Text and glyphs on `accent`.
- `neutral`: Custard catalin: ordinary keys and knobs.
- `onNeutral`: Text and glyphs on `neutral`.
- `stop`: The stop key of a destructive action: black bakelite.
- `stopLegend`: The stop key's legend.
- `error`: Error text and the error jewel.
- `lamp`: The lamp behind a part that has the keyboard focus.
- `lampCore`: The lamp's core, at the edge where its light is strongest: in light mode a deep amber, so that the lamp stands at 3:1 from the cream, chrome and catalin it lies on even in greyscale; in dark mode the lamp itself, bright on the dark.
- `lit`: A legend lit from behind (the switch's I).
- `highlight`: The lamp as chrome and gloss reflect it.
- `scrim`: The room going dark behind a dialog or sheet.
- `teal`: Teal enamel, for ornament and chart series.
- `cream`: Cream enamel, for ornament and chart series.
- `red`: Signal red, for ornament and chart series.
- `chrome`: The metal of bezels, trims and chrome keys: its hue and its depth of colour, over chrome's own light and dark.
- `isLight`: Whether this is the light palette's brightness.
- `litAccent`: The accent lit from behind through glass, as the switch's I is: a slider's or meter's fill, a chart's chosen series in a `slot`.

## `StreamlineTone`: `StreamlineTone.success`

- `neutral`: Nothing in particular: custard catalin, soft ink.
- `info`: For information: blue glass.
- `success`: Done, or well: jade glass.
- `warning`: Needs a look: amber glass.
- `danger`: Failed, or about to destroy something: red glass.

## `StreamlineIcons`: `StreamlineIcon(StreamlineIcons.add)`

`sun`, `moon`, `check`, `plus`, `minus`, `close`, `chevronEnd`, `chevronStart`, `chevronDown`, `chevronUp`, `back`, `forward`, `arrowUp`, `arrowDown`, `clock`, `repeat`, `calendar`, `info`, `success`, `warning`, `error`, `search`, `more`, `menu`, `bookmark`, `book`, `trash`, `settings`, `list`, `home`, `work`, `edit`, `grid`, `bell`, `star`, `send`, `chart`, `filter`, `user`, `timer`, `play`, `pause`, `stop`, `copy`, `archive`, `reveal`, `conceal`, `dragHandle`, `upload`, `save`, `logOut`, `comment`, `refresh`, `offline`, `hash`, `folder`, `file`, `image`, `document`, `command`, `busy`, `sortable`, `clear`
