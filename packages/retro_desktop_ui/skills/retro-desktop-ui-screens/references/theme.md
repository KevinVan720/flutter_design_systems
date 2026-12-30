# Colours, text styles, distances, icons

`theme` is `context.retroDesktopTheme`.

## `RetroDesktopTextTheme`: `theme.textTheme.body`

- `colors`: The colours.
- `typeface`: The fonts.
- `styles`: The app's own styles, which are over these.
- `desk`: Whether they are for a window of 1024 or wider.
- `chrome`: Jersey 15 at 20, for title bars, buttons, tabs and menus.
- `small`: Jersey 15 at 20, for small section headings.
- `sub`: Jersey 15 at 24, for section headings.
- `big`: Jersey 15 at 30, for a large number.
- `head`: Jersey 15 at 30 to 34, for the sentence at the top of a page.
- `title`: Jersey 15 at 40 to 56, for the title of a document.
- `body`: Atkinson at 16, for text.
- `row`: Atkinson at 16, semi-bold, for the title of a row.
- `read`: Atkinson at 17, for longer text.
- `note`: Atkinson at 14, for notes.
- `caption`: Atkinson at 14, semi-bold, for labels.
- `meta`: Atkinson at 14, for secondary text.
- `figure`: Atkinson Mono at 14, for numbers in columns.

## `RetroDesktopColors`: `theme.colors.textSecondary`

- `brightness`: Whether they are for light or for dark mode.
- `desktop`: The desktop behind the windows.
- `desktopThreadLight`: The lighter colour of a pattern on the desktop.
- `desktopThreadDark`: The darker colour of a pattern on the desktop.
- `desktopGlow`: A lighter colour than the desktop, for an app to mark a place on it.
- `platinum`: The grey of windows.
- `platinumLight`: The grey of raised surfaces, such as buttons.
- `platinumDark`: The grey of pressed surfaces.
- `bevelLight`: The bevel at the top and the start.
- `bevelDark`: The bevel at the bottom and the end.
- `bevelDarker`: The darkest bevel.
- `outline`: The border of a window.
- `control`: The border of a control.
- `controlSurface`: The background of a checkbox and a radio button in `RetroDesktopAppearance.chisel`.
- `paper`: The background of what one reads or types, such as fields, lists and documents.
- `paperDim`: A darker background beside `paper`.
- `divider`: The lines between rows.
- `text`: Text.
- `textSecondary`: Secondary text.
- `textTertiary`: Text that matters less than `textSecondary`.
- `highlight`: The accent colour, for the main button, what is selected, and today.
- `highlightDark`: A darker accent colour.
- `highlightMid`: An accent colour between `highlight` and `highlightDark`.
- `highlightContainer`: A light background in the accent colour, for something selected; it is dark in dark mode.
- `onHighlight`: Text and icons on `highlight`.
- `highlightSurfaceTop`: The top of the main button's background.
- `highlightSurfaceMiddle`: The middle of the main button's background.
- `highlightSurfaceBottom`: The bottom of the main button's background.
- `thumbTop`: The top of a scroll bar's thumb.
- `thumbBottom`: The bottom of a scroll bar's thumb.
- `hatch`: The lines in the bars of a chart.
- `shade`: The shadow of a window.
- `glow`: A glow in dark mode; it is transparent in light mode.
- `markLabel`: The background of an icon's name on the desktop.
- `iconPage`: The page of a document icon.
- `iconFold`: The folded corner of a document icon.
- `iconLine`: The lines on a document icon.
- `titleBoxDark`: The darker colour of a title bar's button, which it has while it is pressed.
- `titleBoxLight`: The lighter colour of a title bar's button.
- `binderRingLight`: The lighter colour of a binder ring.
- `binderRingDark`: The darker colour of a binder ring.
- `pixelOutline`: The outline of pixel pictures.
- `tones`: The colours of pictures.
- `chartTones`: The five colours of a chart's series.
- `illustration`: The colours of the pixel sky, the weather and the warning pictures.

## `RetroDesktopSpacing`: `RetroDesktopSpacing.s12`

- `px`: 1, the width of a line.
- `s2`: 2.
- `s4`: 4.
- `s6`: 6.
- `s8`: 8.
- `s10`: 10.
- `s12`: 12.
- `s14`: 14.
- `s16`: 16.
- `s18`: 18.
- `s20`: 20.
- `s24`: 24.
- `s32`: 32.
- `s40`: 40.

## `RetroDesktopTone`: `RetroDesktopTone.warning`

- `info`: Information.
- `success`: Something is done.
- `warning`: Something needs attention.
- `danger`: Something failed, or will be deleted.

## `RetroDesktopGlyphs`: `Icon(RetroDesktopGlyphs.folder)`

`roles`, `folder`, `add`, `alarmClock`, `arrowLeft`, `arrowRight`, `back`, `bell`, `book`, `calendar`, `calendarDays`, `camera`, `check`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronUp`, `circleAlert`, `circleCheck`, `clear`, `clock`, `close`, `cloud`, `cloudCheck`, `cloudRain`, `collapse`, `contacts`, `danger`, `delete`, `devices`, `email`, `expand`, `external`, `eye`, `eyeOff`, `fileText`, `forward`, `hammer`, `hide`, `hourglass`, `inbox`, `info`, `key`, `listChecks`, `location`, `lock`, `menu`, `microphone`, `minus`, `more`, `notebook`, `notifications`, `open`, `pending`, `person`, `phone`, `photos`, `plus`, `refresh`, `remove`, `search`, `send`, `settings`, `share`, `show`, `signOut`, `success`, `sunrise`, `tag`, `time`, `triangleAlert`, `upload`, `user`, `verified`, `warning`, `wind`, `x`
