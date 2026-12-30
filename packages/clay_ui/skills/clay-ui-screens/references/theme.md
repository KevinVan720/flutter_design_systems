# Colours, text styles, distances, icons

`theme` is `ClayTheme.of(context)`.

## `ClayTextTheme`: `theme.textTheme.secondary`

- `display`: A large number, or the title of a start page: 32.
- `headline`: The title of a page: 24.
- `title`: The title of a card or a dialog: 18.
- `body`: Text to read: 16.
- `label`: The label of a button, a tab or a field: 16.
- `secondary`: Less important text, such as a subtitle or a help text: 14.
- `caption`: A caption: 12.

## `ClayColors`: `theme.colors.textSecondary`

- `brightness`: Light or dark.
- `background`: The background of a page.
- `backgroundShade`: The colour of shadows on the `background`.
- `clay`: The colour of raised surfaces, such as buttons, cards and menus.
- `clayShade`: The colour of the shadows of `clay`.
- `well`: The colour of recessed surfaces, such as fields and tracks.
- `text`: Text and icons.
- `textSecondary`: Less important text, such as a subtitle, a help text or a caption.
- `textDisabled`: Text and icons of a disabled component.
- `accent`: The accent colour: the main button and what is chosen.
- `onAccent`: Text and icons on `accent`.
- `accentText`: Text in the accent colour, such as a link.
- `danger`: The surface of a button that destroys something.
- `onDanger`: Text and icons on `danger`.
- `dangerText`: Text about an error, or for an action that destroys something.
- `success`: Text and icons for something that is done or going well.
- `focus`: The light round a component with the keyboard focus.
- `inverse`: The surface of a tooltip and of the values that a chart shows for a picked point.
- `onInverse`: Text on `inverse`.
- `scrim`: The colour over a page behind a dialog or a sheet.
- `light`: The light at the edge of a raised surface.
- `paletteTint`: The pastel colour that goes with the accent colour.
- `chosenTextSecondary`: Less important text on a chosen row; `textSecondary` if none is given.
- `risenTextSecondary`: Less important text on a surface in the colour `risen`; `textSecondary` if none is given.
- `textQuiet`: Text that is even less important than `textSecondary`, such as a day of another month; `textDisabled` if none is given.
- `wellAccentText`: Text in the accent colour on a recessed surface; `accentText` if none is given.
- `risen`: The surface of a chosen option, such as in a segmented button, in tabs or in a sidebar.
- `knob`: The knob of a switch or a slider.
- `knobDisabled`: The knob of a disabled switch or slider.
- `track`: The track of a switch that is off, and the edge of an empty checkbox.
- `trackOff`: The track of a disabled switch or slider.

## `ClayTint`: `ClayTint.mint`

- `peach`: A warm orange.
- `butter`: A soft yellow.
- `mint`: A fresh green.
- `sky`: A clear blue.
- `lilac`: A pale violet.
- `rose`: A soft pink.

## `ClaySpacing`: `ClaySpacing.large`

- `grid`: The step that the distances are made of.
- `hairline`: 2: only for a small correction, and not between two components.
- `tight`: 4.
- `small`: 8.
- `medium`: 12.
- `regular`: 16.
- `roomy`: 20.
- `large`: 24.
- `extraLarge`: 32.
- `huge`: 48.
- `pageMargin(width)`: The margin of a page in a window of `width`: 16 below 600, 24 below 1024, otherwise 32.

## `ClayTagTone`: `ClayTagTone.success`

- `neutral`: No special meaning.
- `accent`: Something new or chosen, in the accent colour.
- `success`: Something done or going well.
- `danger`: Something wrong.
