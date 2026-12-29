# Colours, text styles, distances, icons

`theme` is `KeycapTheme.of(context)`.

## `KeycapTextTheme`: `theme.textTheme.secondary`

- `typeface`: The typeface every style is set in, and its capitals' height, which `KeycapTheme` gives the parts through a `RawTypefaceScope`.
- `display`: The one name or figure a screen leads with: 28 px.
- `title`: A page's title: 22 px.
- `heading`: A top bar's title, a panel's heading, a row's strongest text: 17 px.
- `body`: What people read: 16 px on 24.
- `secondary`: A supporting line: 14 px, muted.
- `label`: A key's legend: 15 px medium.
- `legend`: The capitals printed over a group, tracked: 12 px.
- `figure`: Counts, times and dates that line up: 14 px tabular figures.

## `KeycapColors`: `theme.colors.textMuted`

- `brightness`: Light or dark.
- `background`: The case: the app's background, under everything.
- `well`: A well's background: an opening cut into the case, where a group of rows, a card or a field's text sits.
- `wellPressed`: A row's background while it is pressed.
- `wellShade`: The plate's thickness along a well's top inside edge, a hard band.
- `wellLip`: The light along a well's bottom inside edge.
- `page`: A page's background: a large well that is read or written in (a group of rows, a card, a table, a note's text).
- `pagePressed`: A row's background on a page while it is pressed.
- `pageSelected`: A row's background on a page while it is the chosen one: a plate of modifier plastic.
- `panel`: Keycap plastic laid over the keyboard: a dialog, a sheet, a menu.
- `alpha`: The light keys: a screen's neutral controls.
- `modifier`: The darker keys: secondary controls, and what is latched or current.
- `accent`: The one coloured key: a screen's main action.
- `danger`: A key that destroys something.
- `latchedLegend`: The legend of a latched key: the modifier's in light mode; in dark mode lit by the backlight, so what is chosen shows in a dark room.
- `text`: The colour of text on the case, in a well or on a panel.
- `textMuted`: The colour of supporting text.
- `textDisabled`: The colour of a disabled part's text.
- `accentText`: The accent as a text colour (a link, a text action).
- `dangerText`: The colour of text that says what is wrong.
- `success`: What went right, as text or a mark.
- `info`: A note's colour (`KeycapTone.info`), apart from the accent's text, so a note never reads as a link or a choice: the classic's cobalt, or the ocean's teal where the key itself is cobalt or near it (classic's, lilac's), whichever stands farther from `accentText`, `success`, `text` and `dangerText`.
- `dangerOnKey`: Danger's text on an alpha key: a destructive action that is not the danger key.
- `textOutsideMonth`: A neighbouring month's day in a calendar: quieter than the month's own days, still a day to tap.
- `hintOnKey`: A picker key's hint, with nothing chosen (a date, a time).
- `toastAction`: A toast's action.
- `hairline`: A rule between rows.
- `edge`: The fine edge round a well or a panel, so it reads on any background.
- `focus`: Keyboard focus: the backlight showing round a focused key's foot.
- `shadow`: The colour shadows are cast in.
- `backlight`: The accent key's backlight round its foot (clear in light mode).
- `scrim`: The dim over the page behind a dialog or a sheet.
- `toast`: A toast's panel.
- `onToast`: A toast's text.

## `KeycapSpacing`: `KeycapSpacing.large`

- `grid`: The grid every gap, inset and offset stands on.
- `hairline`: Half a step: a track's inset round its fill, a ring's off its part.
- `tight`: Inside a control: a glyph and its text; keys in a row.
- `small`: Between a label and its field, between lines of one item.
- `medium`: Between keys in an action row.
- `regular`: A well's inset, and the page margin on a phone.
- `large`: Between groups, and the page margin on a tablet.
- `extraLarge`: Between sections, and the page margin on a desktop.
- `huge`: Above a page's first heading on a wide screen.
- `pageMargin(width)`: The page margin for a window `width` wide: 16 on a phone, 24 on a tablet, 32 on a desktop.

## `KeycapTone`: `KeycapTone.success`

- `info`: Something to know.
- `success`: Something went well.
- `warning`: Something to watch.
- `danger`: Something went wrong.
