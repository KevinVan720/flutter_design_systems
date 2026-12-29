# Colours, text styles, distances, icons

`theme` is `ClayTheme.of(context)`.

## `ClayTextTheme`: `theme.textTheme.secondary`

- `display`: A screen's one big figure or a page's hero title: 32.
- `headline`: A page title: 24.
- `title`: A card's or a dialog's title, a row's strong words: 18.
- `body`: Reading text: 16.
- `label`: A control's words (a key, a tab, a field's value): 16.
- `secondary`: Supporting words: a row's subtitle, help under a field: 14.
- `caption`: Small words a person still reads: a section's name, a count: 12.

## `ClayColors`: `theme.colors.textSecondary`

- `brightness`: Light or dark.
- `background`: The pale background every part floats above, and the page's colour.
- `backgroundShade`: The hue of a shadow cast on the background by neutral clay: never grey.
- `clay`: The neutral clay most parts are made of (groups, keys, menus).
- `clayShade`: The neutral clay's shade: its inner shade and its drop shadow.
- `well`: A well pressed into the background (fields, grooves, tracks).
- `text`: Words and glyphs.
- `textSecondary`: Secondary words: subtitles, help, captions.
- `textDisabled`: Words and glyphs of a part turned off: still there to be read on the background, the clay and the well, and clearly quieter than `textSecondary`.
- `accent`: The one confident accent: the primary key, what is on or chosen.
- `onAccent`: Words and glyphs on `accent`.
- `accentText`: The accent as words on the background or on clay (a link, a text key).
- `danger`: The clay of an action that destroys.
- `onDanger`: Words and glyphs on `danger`.
- `dangerText`: Danger as words on the background or on clay.
- `success`: A done or healthy state's words and glyphs.
- `focus`: The glow a focused part takes, seen against the clay and the wells it sits in: a light, the accent's own in light mode and its pale ink in dark mode.
- `inverse`: A toast's clay: the text colour, for a message that floats over everything.
- `onInverse`: Words on `inverse`.
- `scrim`: What dims the page under a dialog or a sheet.
- `light`: The light a volume catches inside its top-leading edge.
- `paletteTint`: The pastel this palette is moulded in, which an icon tile (`ClayIconTile`) takes when it is given no tint of its own: lilac in Clay's own and in Lavender, mint, sky, butter and peach in theirs, and for a brand's own key (`ClayThemeData.from`) the pastel nearest its hue.
- `chosenTextSecondary`: Secondary words on a chosen row's warm plate; `textSecondary` unless given.
- `risenTextSecondary`: Secondary words on risen clay (a time picker's colon on its pill); `textSecondary` unless given.
- `textQuiet`: Quiet words still there to be seen, below `textSecondary`: a calendar's days of the months beside; `textDisabled` unless given.
- `wellAccentText`: The accent's words on a well (a menu's chosen row under the pointer or the keys); `accentText` unless given.
- `risen`: The clay a part rises in when it is chosen out of a groove or a list of places (a segment, a tab, a rail's or a sidebar's place): the clay itself in light mode; in dark mode lifted toward the light, so it reads beside the clay and the background.
- `knob`: A ball rolled along a groove (a switch's, a slider's): white clay in light mode; in dark mode a pale lilac clay, so it stands apart from its groove, off or on, as light mode's white ball does (dark clay on a dark groove all but vanished, and lay darker than an off track).
- `knobDisabled`: A disabled `knob`: halfway back to the clay, still seen on its groove.
- `track`: The groove of a control that is off (a switch's track, an unchecked box's border, an empty cup's): a quiet grey of the text colour, deep enough in light mode and pale enough in dark mode to stand apart from the clay around it, and without hue, so off never reads as a second colour of on.
- `trackOff`: The groove of a control turned off: a ghost of `track`, still there to be seen on the background, in light and dark mode.

## `ClayTint`: `ClayTint.mint`

- `peach`: Warm apricot.
- `butter`: Soft yellow.
- `mint`: Fresh green.
- `sky`: Clear blue.
- `lilac`: Pale violet.
- `rose`: Dusty pink.

## `ClaySpacing`: `ClaySpacing.large`

- `grid`: The grid every space stands on.
- `hairline`: 2: half a step of the grid, for an optical nudge (a line's words set under a figure, a hairline's space), never for a gap between parts.
- `tight`: 4.
- `small`: 8.
- `medium`: 12.
- `regular`: 16.
- `roomy`: 20.
- `large`: 24.
- `extraLarge`: 32.
- `huge`: 48.
- `pageMargin(width)`: The page's margin at `width`: 16 on a phone, 24 on a tablet, 32 on a desk.

## `ClayTagTone`: `ClayTagTone.success`

- `neutral`: Plain clay.
- `accent`: The accent: new, chosen.
- `success`: Done, kept.
- `danger`: Wrong, behind.
