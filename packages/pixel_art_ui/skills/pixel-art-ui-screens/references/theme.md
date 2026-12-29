# Colours, text styles, distances, icons

`theme` is `PixelTheme.of(context)`.

## `PixelTextTheme`: `theme.textTheme.body`

- `display`: The largest words: a figure, a screen's one headline.
- `headline`: A screen's title.
- `title`: A window's or a section's title.
- `body`: Running text.
- `label`: Controls' words: buttons, tabs, fields.
- `caption`: Small print: help, captions, counts.

## `PixelColors`: `theme.colors.textMuted`

- `brightness`: Whether the palette is a light or a dark one.
- `background`: The ground under everything.
- `text`: Words.
- `textMuted`: Secondary words: help, captions, placeholders.
- `textFaint`: The faintest words: disabled labels.
- `edge`: The ink every outline is drawn in.
- `shadow`: The hard shadow under windows, and the dither of a scrim.
- `focus`: The focus cursor: the corner brackets round the focused part.
- `selection`: The wash under chosen things that are not keys: words marked in a field, a calendar's span, a wheel's band, a time field's part.
- `surface`: Windows: cards, dialogs, menus, toasts.
- `well`: Sunken wells: fields, tracks, unchecked boxes.
- `key`: Raised keys: secondary buttons, icon buttons.
- `fill`: The main action's fill: primary buttons, checks, the slider's run.
- `danger`: Errors and loss.
- `success`: Success.
- `warning`: Warnings.
- `info`: Information.
- `isDark`: Whether it is a dark palette.
- `dangerText`: Danger's words on the ground and on a key: its shade in light mode; in dark mode its face, only as much lighter as a key needs.
- `linkText`: A link's words on the ground.

## `PixelRamp`: `theme.colors.success.face`

- `light`: The lit step: a bevel's top and start, a hover.
- `face`: The material's own colour.
- `shade`: The shaded step: a bevel's bottom and end, a press.
- `band`: The front a key stands on, darker than the shade.
- `edge`: The outline.
- `onFace`: Words and glyphs on the face.

## `PixelTone`: `PixelTone.success`

- `info`: For your information.
- `success`: It went well.
- `warning`: Take care.
- `danger`: It went wrong.

## `PixelBadgeTone`: `PixelBadgeTone.success`

- `fill`: The fill colour.
- `neutral`: The key colour: quiet.
- `success`: Good news.
- `warning`: Take care.
- `danger`: Something is wrong, or a count that wants attention.
- `info`: For your information.

## `PixelIcons`: `PixelIcon(PixelIcons.add)`

`back`, `forward`, `close`, `menu`, `more`, `moreV`, `expand`, `collapse`, `chevronStart`, `chevronEnd`, `check`, `indeterminate`, `search`, `calendar`, `clock`, `reveal`, `conceal`, `sortAscending`, `sortDescending`, `sortable`, `dragHandle`, `add`, `remove`, `upload`, `download`, `busy`, `info`, `success`, `warning`, `error`, `home`, `tasks`, `list`, `sliders`, `settings`, `gear`, `play`, `stop`, `pause`, `swap`, `comment`, `user`, `users`, `bell`, `trash`, `edit`, `star`, `heart`, `filter`, `save`, `mail`, `lock`, `folder`, `file`, `image`, `document`, `chart`, `moon`, `sun`, `zap`, `flag`, `link`, `command`, `refresh`, `logOut`, `hash`, `offline`
