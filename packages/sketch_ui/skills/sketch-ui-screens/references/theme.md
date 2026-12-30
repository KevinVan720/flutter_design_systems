# Colours, text styles, distances, icons

`theme` is `context.sketchTheme`.

## `SketchTextTheme`: `theme.textTheme.body`

- `display`: The largest text, as one line on an overview page.
- `headline`: The title of a page.
- `title`: The title of a card, a dialog or an app bar.
- `section`: The title of a section, in `SketchColors.textMuted`.
- `label`: The label of a button, a tab or a field.
- `labelSmall`: Small labels, such as in a tag or a navigation bar.
- `body`: Text to read.
- `bodySmall`: Smaller text, such as a help text, in `SketchColors.textMuted`.
- `strong`: Bold text.
- `figure`: Numbers, all of the same width, so that they line up in a column.
- `handTypeface`: The font of titles and labels.
- `typeface`: The font of longer text and numbers.
- `handCapHeightFactor`: The height of a capital letter in `handTypeface` as a share of the font size, for `RawCapCenter`; 0.7 if the font doesn't say.
- `textCapHeightFactor`: The height of a capital letter in `typeface` as a share of the font size, for `RawCapCenter`; 0.7 if the font doesn't say.
- `typefaces`: Both fonts, for a `RawTypefaceScope`.

## `SketchColors`: `theme.colors.textMuted`

- `brightness`: Light or dark.
- `paper`: The background of a page.
- `surface`: The background of a card, a sidebar or a bar.
- `raised`: The background of a menu and of a switch's thumb.
- `sunk`: The background of a field and of a segmented button.
- `hairline`: The line between rows and below tabs.
- `pencil`: The colour of outlines.
- `text`: The colour of text.
- `textMuted`: The colour of secondary text, such as the second line of a row.
- `disabledLine`: The outline of a disabled control.
- `disabledText`: The text and icons of a disabled control.
- `disabledFill`: The background of a disabled control.
- `scrim`: The colour over a page behind a dialog or a sheet.
- `accent`: The accent colour: the main button, the focus and what is chosen.
- `onAccent`: Text and icons on `accent`.
- `success`: The colour of success.
- `warning`: The colour of a warning.
- `danger`: The colour of an error, and of an action that destroys something.
- `onDanger`: Text on `danger`.
- `info`: The colour of information.
- `accentPressed`: `accent` while it is pressed.
- `dangerPressed`: `danger` while it is pressed.
- `accentHovered`: `accent` while it is hovered.
- `dangerHovered`: `danger` while it is hovered.
- `hoverOverlay`: The colour over a control while it is hovered.
- `pressOverlay`: The colour over a control while it is pressed.

## `SketchSpacing`: `SketchSpacing.regular`

- `tight`: 4: between an icon and its text.
- `small`: 8: between a label and its field.
- `medium`: 12: between buttons side by side.
- `regular`: 16: round the rows of a group, and the margin of a page on a phone.
- `large`: 24: between the fields of a form, and the margin of a page on a tablet.
- `huge`: 32: between columns, and the margin of a page on a desktop.
- `section`: 48: between the sections of a page.
- `pageMargin(width)`: The margin of a page in a window of `width`: 16 below 600, 24 below 1024, otherwise 32.

## `SketchTone`: `SketchTone.success`

- `neutral`: A plain fact.
- `info`: Something to know.
- `success`: Done or in order.
- `warning`: Needs attention.
- `danger`: Failed, or about to destroy something.

## `SketchIcons`: `SketchIcon(SketchIcons.plus)`

`archive`, `arrowDown`, `arrowLeft`, `arrowLeftRight`, `arrowRight`, `arrowUp`, `arrowUpDown`, `bell`, `bookMarked`, `bookOpen`, `bookmark`, `calendar`, `calendarDays`, `calendarRange`, `camera`, `chartNoAxesColumn`, `check`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronUp`, `chevronsUpDown`, `circle`, `circleAlert`, `circleCheck`, `circleHelp`, `circleX`, `clipboardList`, `clock`, `clock3`, `command`, `copy`, `download`, `ellipsis`, `ellipsisVertical`, `externalLink`, `eye`, `eyeOff`, `file`, `flag`, `folder`, `folderInput`, `funnel`, `globe`, `gripVertical`, `headphones`, `heart`, `house`, `image`, `imageOff`, `inbox`, `info`, `library`, `libraryBig`, `link`, `listChecks`, `listFilter`, `loader`, `lock`, `lockOpen`, `logIn`, `logOut`, `mail`, `mapPin`, `menu`, `messageCircle`, `messageSquare`, `mic`, `minus`, `moon`, `moveUp`, `notebookPen`, `paperclip`, `partyPopper`, `pause`, `penLine`, `pencil`, `phone`, `play`, `plus`, `redo2`, `refreshCw`, `rotateCcw`, `save`, `search`, `searchX`, `send`, `settings`, `settings2`, `share2`, `square`, `squareCheck`, `star`, `sun`, `tablet`, `tag`, `timer`, `trash2`, `triangleAlert`, `undo2`, `upload`, `user`, `users`, `wifiOff`, `x`
