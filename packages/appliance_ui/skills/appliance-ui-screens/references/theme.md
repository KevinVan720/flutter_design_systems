# Colours, text styles, distances, icons

`theme` is `context.applianceTheme`.

## `ApplianceTextTheme`: `theme.textTheme.secondary`

- `display`: The largest number or name on a page: 30.
- `title`: The title of a page: 22.
- `heading`: The title in an app bar or on a panel: 17.
- `body`: Text to read: 16.
- `secondary`: Secondary text: 14.
- `label`: The label of a button: 16.
- `legend`: The small heading over a group: 12.
- `figure`: Numbers that line up, all of equal width: 16.

## `ApplianceColors`: `theme.colors.textMuted`

- `brightness`: Light or dark.
- `housingTop`: The page's background at the top.
- `housingBottom`: The page's background at the bottom.
- `surface`: Panels, dialogs and lists.
- `well`: The background of a text field.
- `trough`: The background of a segmented button and a switch.
- `slot`: The dark slot of a slider.
- `keyTop`: A button at the top.
- `keyBottom`: A button at the bottom.
- `keyDownTop`: A button that stays down, at the top.
- `keyDownBottom`: A button that stays down, at the bottom.
- `text`: Text and icons.
- `textMuted`: Secondary text, as a caption or a hint.
- `textDisabled`: The text of a disabled component.
- `hairline`: The line between the rows of a list.
- `seamShade`: The dark half of the line between two surfaces.
- `seamLight`: The light half of the line between two surfaces.
- `shade`: The colour of all shadows.
- `highlight`: The light at the top edge of a button.
- `signal`: The accent colour: the main button and the lights.
- `signalTop`: The main button at the top.
- `signalBottom`: The main button at the bottom.
- `onSignal`: Text and icons on the accent colour.
- `signalText`: Text in the accent colour, as a link.
- `focus`: The light round what has the keyboard focus.
- `lampOff`: A light that is off.
- `danger`: Text for errors and for actions that destroy something.
- `onDanger`: Text and icons on the danger colour.
- `display`: The background of a display, as of a chart or a toast.
- `onDisplay`: Text and numbers on a display.
- `metalLight`: Metal, where light falls on it.
- `metalDark`: Metal in the shade.
- `scrim`: What darkens the page behind a dialog or a sheet.
- `ready`: A light for something that is done.
- `textQuiet`: Fainter text that isn't disabled, as a day of another month; `textMuted` by default.
- `displaySignal`: The accent colour on a display, as the first line of a chart; `signal` by default.

## `ApplianceSpacing`: `ApplianceSpacing.regular`

- `grid`: The step that all distances are made of.
- `tight`: Inside a control, as between a light and its label.
- `hair`: The smallest distance, as between the rows of a tree.
- `nudge`: A very small distance, as between the keys of a shortcut.
- `small`: Between a label and its field, or the lines of one item.
- `medium`: Between buttons side by side.
- `regular`: Inside a panel, and at the sides of a page on a phone.
- `large`: Between groups, and at the sides of a page on a tablet.
- `extraLarge`: Between sections, and at the sides of a page on a desktop.
- `huge`: Above the first heading of a page in a wide window.
- `pageMargin(width)`: The space at the sides of a page in a window of `width`: 16 on a phone, 24 on a tablet and 32 on a desktop.

## `ApplianceTagTone`: `ApplianceTagTone.ready`

- `neutral`: Without a light.
- `signal`: In the accent colour, for something to notice.
- `ready`: With a green light, for something good.
- `danger`: In the danger colour, for something wrong.
