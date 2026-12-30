# Colours, text styles, distances, icons

`theme` is `CyberdeckTheme.of(context)`.

## `CyberdeckTextTheme`: `theme.textTheme.secondary`

- `lettering`: How titles, labels and buttons are written.
- `typeface`: The font of all styles.
- `display`: The title of a page on a tablet or a desktop.
- `title`: The title of a page on a phone.
- `headline`: The title of a dialog or a sheet.
- `figure`: The most important number of a page.
- `heading`: The title of a card.
- `body`: Text.
- `bodyStrong`: The first line of a row.
- `secondary`: The second line of a row, and less important text.
- `label`: The label of a button.
- `labelSmall`: The label of a small button or a chip.
- `tab`: The label of a tab.
- `caption`: The label of a field, the title of a section, and the titles of a table's columns.
- `tag`: The text of a tag.
- `nav`: The labels of the navigation.
- `mono`: Codes, times and numbers, with all digits equally wide.

## `CyberdeckColors`: `theme.colors.textMuted`

- `brightness`: Whether they are for light or dark mode.
- `background`: The background of a page.
- `surface`: The background of a card.
- `raised`: The background of what is above a page, such as a dialog, a menu or a toast.
- `well`: The background of a text field and of a switch.
- `rule`: Lines between rows, and the outline of a card.
- `edge`: The outline of a control, such as a text field.
- `text`: Text.
- `textMuted`: Less important text, such as the second line of a row.
- `textFaint`: Hints and disabled text.
- `disabled`: The background of a disabled control.
- `scrim`: What covers the page behind a dialog.
- `fill`: The main colour, for the most important button and for what is chosen.
- `onFill`: Text and icons on `fill`.
- `fillEdge`: The outline of something in `fill`: the same colour in dark mode, and one that can be seen on a light page in light mode.
- `line`: The second colour, for the outline of a button.
- `lineText`: The second colour for text, such as a link.
- `mark`: The third colour, for the second series of a chart.
- `focus`: The background of a button while it is pressed.
- `focusMark`: The keyboard focus.
- `focusOnFill`: The keyboard focus on `fill`.
- `onFocus`: Text and icons on `focus`.
- `info`: Information.
- `success`: Done, or good.
- `warning`: Needs attention.
- `danger`: Failed, or deletes something.
- `onDanger`: Text and icons on `danger`.

## `CyberdeckSpacing`: `CyberdeckSpacing.large`

- `grid`: The step.
- `tight`: The smallest distance.
- `small`: Between a label and its control.
- `medium`: In a small group.
- `regular`: Inside a card, and between the fields of a form.
- `large`: Between groups.
- `extraLarge`: Between sections.
- `huge`: Above the first section of a page on a desktop.
- `pageMargin(width)`: The margin of a page in a window that is `width` wide.

## `CyberdeckTagTone`: `CyberdeckTagTone.success`

- `neutral`: Nothing special.
- `info`: Information.
- `success`: Done, or good.
- `warning`: Needs attention.
- `danger`: Failed, or late.
- `fill`: Chosen, or new.
