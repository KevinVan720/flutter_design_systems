# Colours, text styles, distances, icons

`theme` is `context.applianceTheme`.

## `ApplianceTextTheme`: `theme.textTheme.secondary`

- `display`: The one figure or name a screen leads with: 30 px.
- `title`: A page's title: 22 px.
- `heading`: A top bar's title, a faceplate's heading: 17 px.
- `body`: What people read: 16 px.
- `secondary`: A supporting line: 14 px, muted.
- `label`: A key's legend: 16 px medium.
- `legend`: The caps legend printed over a group: 12 px, tracked; set it in capitals.
- `figure`: Figures that line up (a price, a count): tabular, 16 px medium.

## `ApplianceColors`: `theme.colors.textMuted`

- `brightness`: Light or dark.
- `housingTop`: The housing's grained plastic at the top of a bar or a page.
- `housingBottom`: The housing's grained plastic at the bottom.
- `surface`: A faceplate: the smooth plastic every reading surface is.
- `well`: A field's sunken well.
- `trough`: A selector's or a switch's sunken trough.
- `slot`: A slider's dark slot.
- `keyTop`: A key's plastic at its top.
- `keyBottom`: A key's plastic at its bottom.
- `keyDownTop`: A latched key's plastic at its top (it sits low, in shade).
- `keyDownBottom`: A latched key's plastic at its bottom.
- `text`: The printed legends: titles, words, glyphs.
- `textMuted`: Secondary legends: a row's supporting line, a caption, a field's hint.
- `textDisabled`: A disabled part's legend.
- `hairline`: A hairline seam between rows of one faceplate.
- `seamShade`: The parting line's shaded side.
- `seamLight`: The parting line's lit side, just below it.
- `shade`: The colour every shade is cast in, at its own strength.
- `highlight`: The highlight the light leaves on a raised part's top edge.
- `signal`: The signal: the main key's plastic, a lamp's light.
- `signalTop`: The signal key's plastic at its top.
- `signalBottom`: The signal key's plastic at its bottom.
- `onSignal`: Legends on the signal key.
- `signalText`: The signal as words (a link, a price you can act on), on the housing, a faceplate, a well and a key.
- `focus`: The focus backlight round a focused key's foot, on the housing and on a faceplate.
- `lampOff`: A lamp that is out.
- `danger`: A destructive action's legend, and an error's.
- `onDanger`: Legends on a danger key.
- `display`: A display window's glass (a chart's, a readout's, a toast's): in light mode a pale LCD, in dark mode smoked glass.
- `onDisplay`: A display's figures: dark segments on light mode's LCD, a highlighted legend on dark mode's glass.
- `metalLight`: Brushed aluminium in the light.
- `metalDark`: Brushed aluminium in shade.
- `scrim`: What dims the housing under a lid.
- `ready`: The ready lamp: a job done, a success.
- `textQuiet`: Quiet legends that still read apart from a disabled one (`textDisabled`): a day outside the month.
- `displaySignal`: The signal on a display's glass: a chart's first trace.

## `ApplianceSpacing`: `ApplianceSpacing.regular`

- `grid`: The grid every gap, inset and offset stands on.
- `tight`: Inside a control: a lamp and its text.
- `hair`: A hairline, under the grid: a tree's rows apart, a scroll thumb in its track, a small picture in its ring, a tag's key off its neighbours.
- `nudge`: Two hairlines, under the grid: the caps of one shortcut, a picture in its ring, a term over its value on a phone.
- `small`: Between a label and its field, between lines of one item.
- `medium`: Between keys in a row, a short gap.
- `regular`: A faceplate's inset, and the page margin on a phone.
- `large`: Between groups, and the page margin on a tablet.
- `extraLarge`: Between sections, and the page margin on a desktop.
- `huge`: Above a page's first heading on a wide screen.
- `pageMargin(width)`: The page margin for a window `width` wide: 16 on a phone, 24 on a tablet, 32 on a desktop.

## `ApplianceTagTone`: `ApplianceTagTone.ready`

- `neutral`: Plain: printed on the plate.
- `signal`: Worth noticing: the signal's text colour, its lamp lit.
- `ready`: All well: the ready lamp lit.
- `danger`: Wrong or gone: the danger colour, its lamp in red.
