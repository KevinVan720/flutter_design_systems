# Colours, text styles, distances, icons

`theme` is `OneTheme.of(context)`.

## `OneTextTheme`: `theme.textTheme.body`

- `typeface`: The font of all styles.
- `display`: A large number, such as that of a timer.
- `largeTitle`: The large title above a page.
- `headline`: The title of a page in its bar, and the number of a stat tile or a chart.
- `title`: The title of a dialog, a sheet or a banner.
- `heading`: The title above a group of rows.
- `body`: The first line of a row, and text in a field and on a card.
- `bodyStrong`: `body` in bold, for what matters more, such as the open destination.
- `reading`: Longer text, as in a dialog or a message.
- `secondary`: A second line, a value at the end of a row, and the label of a field.
- `label`: The label of a control.
- `control`: The label of a chip or a small button.
- `caption`: The smallest text, such as below an icon in the navigation bar.

## `OneColors`: `theme.colors.inkSoft`

- `brightness`: Whether they are for light or dark mode.
- `page`: The background of a page.
- `card`: A card or a group of rows on the page.
- `sheet`: A sheet; the cards on it have the colour `cardOnSheet`.
- `cardOnSheet`: A card or a group of rows on a sheet.
- `side`: A side sheet.
- `float`: A dialog.
- `menu`: A menu, a popover and a tooltip.
- `bar`: What is above a page: the navigation bar of a phone, the round button beside it, and the buttons at the top once the page has scrolled.
- `field`: A text field above the bottom of a page.
- `chosen`: The open destination in a sidebar, and a chosen row.
- `fill`: A grey button, a chosen tab, and the background of segments.
- `fillOnSheet`: The same on a sheet or in a dialog.
- `segments`: The bar behind a few segments on a card.
- `segment`: The chosen one of these segments.
- `onSegment`: Text on `segment`.
- `tint`: A card that leads to other pages, for your own.
- `toast`: A toast.
- `onToast`: Text on `toast`.
- `cell`: A day in a calendar.
- `off`: A switch that is off, the ring of a checkbox or a radio button, and the line of a field.
- `track`: The empty part of a slider or a progress bar.
- `knob`: The knob of a switch.
- `thumb`: The middle of a slider's knob, which has a ring in the accent colour.
- `ink`: Text.
- `inkSoft`: The line below a large title, and text that is a little less important.
- `inkMuted`: Text that is less important, such as a second line, the title of a group or a value at the end of a row.
- `hint`: The hint in an empty field.
- `inkOff`: Text of something that is disabled.
- `accent`: The accent colour: what is on, what is chosen, and the main button.
- `onAccent`: Text and icons on `accent`.
- `accentInk`: Text in the accent colour, such as what is chosen for a setting.
- `danger`: An error, and an action that deletes something.
- `success`: Something that went well.
- `warning`: Something to be careful about.
- `sunday`: Sundays in a calendar.
- `badge`: The number on the icon of a destination.
- `rule`: The line between two rows.
- `split`: The short line before a switch and between the buttons of a dialog.
- `dots`: The dotted line after a title and in a menu.
- `outline`: The outline of a grey button above a page.
- `grip`: The handle at the top of a sheet.
- `wash`: The colour that is laid over a component when it is pressed, and half as strongly when it is hovered.
- `scrim`: What dims the page behind a dialog or a sheet.
- `isDark`: Whether it is a dark theme.
- `strong`: These colours for the system setting for more contrast.

## `OneTone`: `OneTone.success`

- `neutral`: No special meaning.
- `accent`: What matters most on the page.
- `success`: Something went well.
- `warning`: Something to be careful about.
- `danger`: Something is wrong, or deletes something.

## `OneIcons`: `OneIcon(OneIcons.add)`

`home`, `homeOutline`, `checklist`, `chart`, `settings`, `time`, `folder`, `folderOutline`, `bell`, `user`, `tag`, `flag`, `target`, `globe`, `palette`, `moon`, `sun`, `type`, `calendarFilled`, `clockFilled`, `infoFilled`, `done`, `book`, `grid`, `shop`, `compass`, `puzzle`, `brush`, `play`, `stop`, `pause`, `star`, `chat`, `chatOutline`, `sparkle`, `sheet`, `add`, `remove`, `close`, `check`, `search`, `filter`, `more`, `menu`, `sidebar`, `back`, `forward`, `go`, `updown`, `chevronDown`, `chevronUp`, `chevronEnd`, `chevronStart`, `sortable`, `sort`, `swap`, `arrowBack`, `arrowForward`, `arrowUp`, `arrowDown`, `edit`, `trash`, `copy`, `share`, `upload`, `repeat`, `undo`, `attach`, `microphone`, `picture`, `pipette`, `document`, `layers`, `logOut`, `calendar`, `clock`, `timer`, `reveal`, `conceal`, `info`, `success`, `warning`, `error`, `clear`, `dragHandle`, `busy`, `checklistOutline`, `settingsOutline`, `starOutline`, `flagOutline`, `bellOutline`, `userOutline`, `tagOutline`, `hourglass`, `sliders`, `note`, `brightness`
