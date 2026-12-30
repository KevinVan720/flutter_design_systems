# Colours, text styles, distances, icons

`theme` is `LacquerTheme.of(context)`.

## `LacquerTextTheme`: `theme.textTheme.secondary`

- `typeface`: The font of `body`, `secondary`, `label` and `button`, used to centre them.
- `displayTypeface`: The font of `display`, `title`, `heading` and `figure`, used to centre them.
- `display`: The title of a page.
- `title`: The title of a bar, a dialog or a sheet.
- `heading`: The heading of a card.
- `body`: Text to read.
- `secondary`: Secondary text.
- `label`: A label above a section, a field or a table.
- `button`: The label of a button.
- `figure`: A number that matters, such as an amount.
- `untracked`: These styles without extra space between the letters, for scripts whose letters join, such as Arabic.

## `LacquerColors`: `theme.colors.textMuted`

- `brightness`: Light or dark.
- `background`: The background of the page.
- `surface`: The background of cards, lists and bars.
- `raised`: The background of dialogs, sheets, menus and toasts.
- `sunk`: The background of fields and checkboxes.
- `line`: A thin line, such as between two rows.
- `lineStrong`: The border of an empty control, such as a field.
- `text`: Text and icons.
- `textMuted`: Secondary text, such as a hint.
- `textDisabled`: Text and icons of a disabled control.
- `disabled`: The background of a disabled control.
- `accent`: The metal colour for text and icons, such as a text button.
- `metal`: The metal colour: lines, frames and knobs, and in dark mode the main button.
- `lacquer`: The background of what is selected, such as a tab, and in light mode the main button.
- `onLacquer`: Text and icons on `lacquer`.
- `info`: Information.
- `success`: Something that is done.
- `warning`: A warning.
- `danger`: An error, or something destructive.
- `onDanger`: Text on `danger`.
- `onMetal`: Text and icons on `metal`.
- `lineOnLacquer`: Lines on `lacquer`.
- `textOutsideMonth`: A day of another month in a calendar; `textDisabled` unless you set it.
- `metalLight`: A lighter `metal`, for the top of a metal surface.
- `metalDark`: A darker `metal`, for the bottom of a metal surface.
- `inlay`: The thin line inside the border of a component.
- `inlayOnMetal`: The thin line inside the border of a component in `metal`.
- `focusOverlay`: The colour over the background of a field with the focus.
- `chosen`: The background of a selected row.
- `eggshell`: An ivory colour, such as for `LacquerEggshellBand`.
- `eggshellMosaic`: Two darker shades of `eggshell`, and the colour between the pieces of the mosaic.
- `shagreen`: A grey-green, such as for a switch that is on.
- `ebony`: A dark brown, such as for a switch that is off.
- `ebonyGrain`: The grain in `ebony`, a little lighter.
- `seal`: The red mark at the end of a field with an error.
- `stone`: The light and the dark shade of a selected radio button.
- `dangerFill`: The background and the text of a main button for something destructive.
- `scrim`: The colour over the page behind a dialog or a sheet.
- `sheen`: The light across the top of a large surface.

## `LacquerSpacing`: `LacquerSpacing.large`

- `hairline`: 2: the smallest step.
- `tight`: 4: between the destinations of a side navigation.
- `small`: 8: between buttons in a row.
- `medium`: 12: between an icon and its text.
- `regular`: 16: the page margin on a phone.
- `large`: 24: the page margin on a tablet, and between the fields of a form.
- `extraLarge`: 32: the page margin on a desktop, and between groups on a page.
- `huge`: 48: below the last thing on a page that scrolls.
- `pageMargin(width)`: The page margin for a window `width` wide: 16 on a phone, 24 on a tablet, 32 on a desktop.

## `LacquerTone`: `LacquerTone.success`

- `neutral`: Nothing special.
- `info`: Information.
- `success`: Something that is done.
- `warning`: A warning.
- `danger`: An error, or something that is late.
