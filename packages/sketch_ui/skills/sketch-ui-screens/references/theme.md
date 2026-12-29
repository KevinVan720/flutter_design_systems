# Colours, text styles, distances, icons

`theme` is `context.sketchTheme`.

## `SketchTextTheme`: `theme.textTheme.body`

- `display`: An overview's one big line.
- `headline`: A page's name.
- `title`: A card's, a dialog's or a top bar's name.
- `section`: A section's name over a group of rows, in the muted text colour.
- `label`: A key's, a tab's, a place's or a field's text.
- `labelSmall`: A tag's or a phone bar's place's text.
- `body`: Words to read.
- `bodySmall`: A second line, help under a field, in the muted text colour.
- `strong`: Words to read, bold.
- `figure`: Numbers, tabular, so columns align.
- `handTypeface`: The hand the text you scan are set in (`caveat` by default): its family, fallbacks and cap height.
- `typeface`: The hand the text you read are set in (`shantellSans` by default).
- `handCapHeightFactor`: The scanning hand's capitals over its size, for `RawCapCenter`: its typeface's cap height, else 0.7.
- `textCapHeightFactor`: The reading hand's capitals over its size: its typeface's cap height, else 0.7.
- `typefaces`: The two hands, each with the capitals it centres by: the surfaces `SketchTheme` lists in its `RawTypefaceScope`, so a label in either centres as Sketch measured it.

## `SketchColors`: `theme.colors.textMuted`

- `brightness`: Light or dark.
- `paper`: The page's paper.
- `surface`: A sheet laid on the paper: a card, a side column, a bar.
- `raised`: The brightest sheet: a switch's thumb, a menu.
- `sunk`: Paper pressed in: a field's minimum, a segmented row's track.
- `hairline`: The light hairline between rows and under tabs, drawn by hand: data stays neat.
- `pencil`: The pencil: every drawn outline at rest.
- `text`: The text.
- `textMuted`: Words that step back: a row's second line, a section's name.
- `disabledLine`: The line of a part that is off: under its text, as faint as a pencil line held back.
- `disabledText`: Words and marks of a part that is off, on `disabledFill` and on every paper: the state told by the muted fill and the single faint line.
- `disabledFill`: The paper inside a part that is off.
- `scrim`: What dims the page under a dialog or a sheet.
- `accent`: The one accent colour: the main action, the focus scribble, what is chosen.
- `onAccent`: Text on the accent.
- `success`: Done, saved, read.
- `warning`: Needs a look.
- `danger`: A loss, an error.
- `onDanger`: Text on `danger`.
- `info`: A note, for information.
- `accentPressed`: The accent under a finger: darker in light mode, toward `onAccent` in dark mode.
- `dangerPressed`: `danger` under a finger.
- `accentHovered`: The accent under a pointer: halfway to `accentPressed`.
- `dangerHovered`: `danger` under a pointer: halfway to `dangerPressed`.
- `hoverOverlay`: The faint graphite overlay under a pointer: under 3:1 on purpose, as a state layer is; the part's own line still marks it.
- `pressOverlay`: The deeper overlay under a finger.

## `SketchSpacing`: `SketchSpacing.regular`

- `tight`: 4.
- `small`: 8.
- `medium`: 12.
- `regular`: 16.
- `large`: 24.
- `huge`: 32.
- `section`: 48.
- `pageMargin(width)`: A page's margin for a window `width` wide: 16 on a phone, 24 on a tablet, 32 on a desk.

## `SketchTone`: `SketchTone.success`

- `neutral`: A plain fact.
- `info`: Something to know.
- `success`: Done, well.
- `warning`: Needs a look.
- `danger`: Wrong, or lost.

## `SketchIcons`: `SketchIcon(SketchIcons.plus)`

`archive`, `arrowDown`, `arrowLeft`, `arrowLeftRight`, `arrowRight`, `arrowUp`, `arrowUpDown`, `bell`, `bookMarked`, `bookOpen`, `bookmark`, `calendar`, `calendarDays`, `calendarRange`, `camera`, `chartNoAxesColumn`, `check`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronUp`, `chevronsUpDown`, `circle`, `circleAlert`, `circleCheck`, `circleHelp`, `circleX`, `clipboardList`, `clock`, `clock3`, `command`, `copy`, `download`, `ellipsis`, `ellipsisVertical`, `externalLink`, `eye`, `eyeOff`, `file`, `flag`, `folder`, `folderInput`, `funnel`, `globe`, `gripVertical`, `headphones`, `heart`, `house`, `image`, `imageOff`, `inbox`, `info`, `library`, `libraryBig`, `link`, `listChecks`, `listFilter`, `loader`, `lock`, `lockOpen`, `logIn`, `logOut`, `mail`, `mapPin`, `menu`, `messageCircle`, `messageSquare`, `mic`, `minus`, `moon`, `moveUp`, `notebookPen`, `paperclip`, `partyPopper`, `pause`, `penLine`, `pencil`, `phone`, `play`, `plus`, `redo2`, `refreshCw`, `rotateCcw`, `save`, `search`, `searchX`, `send`, `settings`, `settings2`, `share2`, `square`, `squareCheck`, `star`, `sun`, `tablet`, `tag`, `timer`, `trash2`, `triangleAlert`, `undo2`, `upload`, `user`, `users`, `wifiOff`, `x`
