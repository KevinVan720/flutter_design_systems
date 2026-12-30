# Colours, text styles, distances, icons

`theme` is `context.studioTheme`.

## `StudioTextTheme`: `theme.textTheme.body`

- `display`: The largest text, as one number on a page.
- `headline`: The heading of a page.
- `title`: The title of a bar, a dialog or a row.
- `body`: Text to read.
- `label`: The text of a control.
- `secondary`: Secondary text.
- `legend`: A small label on the metal, in spaced capitals where the language has them (`StudioLegend` does that).
- `readout`: The numbers of a readout, all of the same width.
- `caption`: A short note below a field, or a time.

## `StudioColors`: `theme.colors.legendMuted`

- `brightness`: Whether these are the colours of light or dark mode.
- `chassis`: The background of a page, round the panels.
- `chassisLow`: The background at the bottom, as it has a gradient.
- `panel`: A panel.
- `panelLow`: A panel at the bottom.
- `bar`: The bars at the top and the bottom of a page.
- `barLow`: A bar at the bottom.
- `legend`: Text on the metal.
- `legendMuted`: Secondary text on the metal: the background, a panel or a bar.
- `groove`: The dark line of a groove.
- `edgeLight`: The light on a top edge, and on the lower edge of a groove.
- `display`: A display.
- `displayLow`: A display at the bottom.
- `onDisplay`: Text on a display.
- `onDisplayMuted`: Secondary text on a display, or on the metal round it.
- `displayLine`: The line between rows on a display.
- `readout`: The glass of a readout: dark in dark mode, pale and lit from behind in light mode.
- `readoutLow`: The glass of a readout at the bottom.
- `key`: A button.
- `keyLow`: A button at the bottom.
- `onKey`: The text and icons on a button.
- `disabled`: Text on something that is disabled.
- `slot`: The dark slot of a switch or a slider.
- `cap`: The knob of a switch or a slider.
- `capLow`: The knob of a switch or a slider at the bottom.
- `indicator`: The accent, for a light that is on, a lit button and a glowing number.
- `onIndicator`: Text on `indicator`.
- `litLegend`: Text in the accent colour on the metal, a display or a button.
- `lampOff`: A light that is off.
- `danger`: A running recording, an error or the light of a button that destroys something.
- `onDanger`: Text on `danger`.
- `dangerLegend`: Text in the danger colour on the metal or on a display.
- `focusRing`: The light of the keyboard focus.
- `shadow`: All shadows.
- `glow`: The glow round a light or a lit text.
- `lampEdge`: The edge of a light that is off, and of an empty star.
- `keyDangerLegend`: The text of a button that destroys something; `dangerLegend` when not given.
- `lightInDark`: The accent on a dark surface, as in the slot of a switch or on `litKey`.
- `litKey`: The surface of the main button, dark grey in light and dark mode.
- `litKeyLow`: The main button at the bottom.
- `onLitKey`: The text of the main button; when not given, `indicator` a little lighter.
- `onLitKeyDanger`: The text of a main button that destroys something.
- `onLitKeyOff`: The text of the main button when it is disabled.
- `litReadout`: Whether the readouts are pale and lit from behind, as in light mode.
- `onReadout`: Text on a readout.
- `onReadoutMuted`: Secondary text on a readout, as the values beside the chosen one of a wheel.
- `readoutLit`: The lit numbers of a readout.
- `readoutDim`: A fainter colour on a readout, as for a third line of a chart.
- `scrim`: The colour over a page behind a dialog or a sheet.

## `StudioSpacing`: `StudioSpacing.regular`

- `grid`: The step that all spaces are a multiple of.
- `hair`: Half a step, for use inside a small component only, as between a title and its subtitle.
- `tight`: Between a light or an icon and its text.
- `small`: Between a label and its field, or between the lines of an item.
- `medium`: Between the buttons of a row, and the margin of a page on a phone.
- `regular`: The padding of a panel and of a row.
- `large`: Between groups, and the margin of a page on a tablet.
- `extraLarge`: Between sections, and the margin of a page on a desktop.
- `huge`: Above the first heading of a page in a wide window.
- `pageMargin(width)`: The margin of a page in a window of `width`: 12 on a phone, 24 on a tablet and 32 on a desktop.

## `StudioTagTone`: `StudioTagTone.lit`

- `plain`: Nothing special, without a light.
- `lit`: Something active or new, with its light on.
- `danger`: Something wrong, with a red light.
