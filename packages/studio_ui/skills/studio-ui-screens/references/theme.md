# Colours, text styles, distances, icons

`theme` is `context.studioTheme`.

## `StudioTextTheme`: `theme.textTheme.body`

- `display`: The one big thing on a screen: a large figure, an Overview's line.
- `headline`: A page's object: an episode's title.
- `title`: A bar's or a dialog's title, a row's title.
- `body`: What people read.
- `label`: A control's text, sentence case.
- `secondary`: Supporting lines.
- `legend`: An engraved panel legend: small capitals with tracking in scripts that have capitals (`StudioLegend` sets it).
- `readout`: Figures in a readout window: tabular, glowing.
- `caption`: A short note under a field, a timestamp.

## `StudioColors`: `theme.colors.legendMuted`

- `brightness`: Light mode (a bright room) or dark mode (low light).
- `chassis`: The frame round the panels: the page behind everything.
- `chassisLow`: The chassis's lower tone (its gradient falls to it).
- `panel`: A panel module's metal, lit from the top.
- `panelLow`: The panel's lower tone.
- `bar`: The faceplate of the top bar and the bottom bar.
- `barLow`: The bar's lower tone.
- `legend`: Text printed on the metal.
- `legendMuted`: Secondary print on the metal, readable on every metal it is printed on: the chassis, a panel and a bar, at their tops and their lower tones.
- `groove`: A machined groove's dark line.
- `edgeLight`: The light catching a top edge (and a groove's lower lip).
- `display`: A glass display's surface at its top.
- `displayLow`: The display's lower tone.
- `onDisplay`: Text on a display.
- `onDisplayMuted`: Supporting text on a display, readable on its glass and on the metal round it (a row laid on a panel or on the chassis).
- `displayLine`: A rule between rows on a display.
- `readout`: A readout window's glass: in dark mode dark, in light mode pale and lit from behind by the indicator.
- `readoutLow`: The readout's lower tone.
- `key`: A key's cap at its top.
- `keyLow`: The key's lower tone.
- `onKey`: A key's legend.
- `disabled`: A legend that cannot be pressed.
- `slot`: The dark slot a toggle's or a fader's cap rides in.
- `cap`: A toggle's or a fader's metal cap at its top.
- `capLow`: The cap's lower tone.
- `indicator`: The indicator light: a lit lamp, a backlit key, a glowing readout.
- `onIndicator`: Text on a lit key's cap.
- `litLegend`: A lit legend on the metal, a display or a key: `indicator` in dark mode, a deeper amber in light mode, readable on each.
- `lampOff`: A lamp that is off: a dark dimple.
- `danger`: A live recording, a failure, a destructive key's light.
- `onDanger`: Text on `danger`.
- `dangerLegend`: A destructive legend on the metal or a display, readable on each.
- `focusRing`: The keyboard focus ring, standing out from the metal and the keys.
- `shadow`: Every cast and inner shadow.
- `glow`: The glow round a lit lamp or a backlit legend.
- `lampEdge`: An unlit lamp's edge: the bezel round its dark glass, an unlit star's outline.
- `keyDangerLegend`: A destructive plain key's legend: the colour given, else `dangerLegend`.
- `lightInDark`: The light where it shows through the dark: in a switch's or a fader's slot, in the graphite main key's lamp and legend.
- `litKey`: The main key's cap: graphite in light and dark mode, so its legend can be lit. (Amber means on: the main key is not filled with it; its legend and its lamp are lit.)
- `litKeyLow`: The main key's lower tone.
- `onLitKey`: The main key's lit legend: the colour given, else the indicator a little whiter.
- `onLitKeyDanger`: A destructive main key's lit legend: red light, readable on `litKey`.
- `onLitKeyOff`: The main key's legend with no power: unlit, still readable.
- `litReadout`: Whether the readout windows are pale glass lit from behind (in light mode) rather than dark glass (in dark mode), read off `readout` itself.
- `onReadout`: Text on a readout window's glass: warm white on the dark glass; on the lit glass a near-black in the glass's own hue (warm on the look's amber pane).
- `onReadoutMuted`: Supporting text on a readout window's glass (a drum's figures round the chosen one): the colour given, else the look's muted text colour in the glass's hue.
- `readoutLit`: A readout's lit figures and segments: the colour given, else `indicator` glowing on the dark glass, on the lit glass the indicator half-way to the pane's colour (as a backlit LCD's figures are dark), under a white light the pane's own near-black (`onReadout`).
- `readoutDim`: A dimmer light on a readout (a third trace): the colour given, else `readoutLit` a little under half-way to the glass, but never so near it that a line is lost on it.
- `scrim`: The dimming over a page under a dialog or a sheet.

## `StudioSpacing`: `StudioSpacing.regular`

- `grid`: The grid every gap, inset and offset stands on.
- `hair`: Half the grid, only inside one small part: a meter's segments from their window, a bank key's glyph from its legend, a subtitle from its title, the rows of the side panel, half the gap between a bank's keys.
- `tight`: Inside a control: a lamp and its text, an icon and its text.
- `small`: Between a label and its field, between the lines of one item.
- `medium`: Between keys in a row; the page margin on a phone.
- `regular`: A panel's and a row's inset.
- `large`: Between groups; the page margin on a tablet.
- `extraLarge`: Between sections; the page margin on a desktop.
- `huge`: Above a page's first heading on a wide screen.
- `pageMargin(width)`: The page margin for a window `width` wide: 12 on a phone (panels sit in the chassis as modules in a rack), 24 on a tablet, 32 on a desktop.

## `StudioTagTone`: `StudioTagTone.lit`

- `plain`: Unlit: neutral text on the display's glass.
- `lit`: Its lamp lit: something live (new, on space).
- `danger`: Its lamp red: something wrong.
