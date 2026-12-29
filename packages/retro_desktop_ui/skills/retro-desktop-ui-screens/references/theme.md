# Colours, text styles, distances, icons

`theme` is `context.retroDesktopTheme`.

## `RetroDesktopTextTheme`: `theme.textTheme.body`

- `colors`: The color palette used by this scope.
- `typeface`: The faces the styles are set in.
- `styles`: An app's own styles, merged over the derived ones.
- `desk`: Whether the styles are a desk's (from 1024 wide up), not a phone's.
- `chrome`: Jersey 15 at 20, for title bars, buttons, tabs and menus.
- `small`: Jersey 15 at 20, for section heads.
- `sub`: Jersey 15 at 24, for section heads.
- `big`: Jersey 15 at 30, for a stat.
- `head`: Jersey 15 at 30 to 34, for a page's sentence.
- `title`: Jersey 15 at 40 to 56, for a document's title.
- `body`: Atkinson at 16.
- `row`: Atkinson at 16 semi-bold, for rows.
- `read`: Atkinson at 17 on 28, to read.
- `note`: Atkinson at 14, for a note.
- `caption`: Atkinson at 14 semi-bold, for labels.
- `meta`: Atkinson at 14, for what is quietest.
- `figure`: Atkinson Mono, 14: values that must align.

## `RetroDesktopColors`: `theme.colors.textSecondary`

- `brightness`: Light or dark: `Brightness.dark` for the dark colours.
- `desktop`: The desktop's background.
- `desktopThreadLight`: The light thread of the desktop's weave.
- `desktopThreadDark`: The dark thread of the desktop's weave.
- `desktopGlow`: A lighter background, for a host that marks a place on the desk (the look's own desk is flat: nothing glows).
- `platinum`: The machine's grey for window bodies, named for the late-90s platinum desktop, whose grey plates these are (Chisel draws its plates in them too).
- `platinumLight`: The machine's grey for raised surfaces.
- `platinumDark`: The machine's grey for pressed surfaces.
- `bevelLight`: The bevel on the top and the start.
- `bevelDark`: The bevel on the bottom and the end.
- `bevelDarker`: The bevel's deeper shade, on ridges and grips.
- `outline`: The line that frames a window.
- `control`: The line round a control: a token of its own, so dark mode can lift it off the graphite.
- `controlSurface`: The fill of Chisel's checkbox and radio wells: the paper, as a field's, so a well reads as one in dark mode too.
- `paper`: Your content's background: wells, fields and the page of a document.
- `paperDim`: A dimmer paper beside `paper`.
- `divider`: The rules between rows.
- `text`: Words and data.
- `textSecondary`: What reads after `text`.
- `textTertiary`: What reads after `textSecondary`.
- `highlight`: The highlight, which means one thing: the act and now.
- `highlightDark`: A deeper step of `highlight`.
- `highlightMid`: A middle step of `highlight`.
- `highlightContainer`: The background of a selected or lit part, tinted by `highlight`: pale in light mode, deep in dark mode.
- `onHighlight`: Words and glyphs that stand on `highlight`.
- `highlightSurfaceTop`: The default button's surface at its top.
- `highlightSurfaceMiddle`: The default button's surface at its middle.
- `highlightSurfaceBottom`: The default button's surface at its bottom.
- `thumbTop`: The scroll thumb's surface at its top.
- `thumbBottom`: The scroll thumb's surface at its bottom.
- `hatch`: The hatch colour of a data bar.
- `shade`: The colour of window shadows.
- `glow`: The lamp's glow in dark mode (nothing in light mode).
- `markLabel`: The background under a desktop mark's name.
- `iconPage`: A document icon's page.
- `iconFold`: A document icon's fold.
- `iconLine`: The lines on a document icon.
- `titleBoxDark`: A title bar box's surface while it is pressed; at rest the surface is midway between this and `titleBoxLight`.
- `titleBoxLight`: The lighter end of a title bar box's surface: at rest the box is painted midway between `titleBoxDark` and this.
- `binderRingLight`: The lighter end of a binder ring's surface: the ring is painted midway between this and `binderRingDark`.
- `binderRingDark`: The darker end of a binder ring's surface: the ring is painted midway between `binderRingLight` and this.
- `pixelOutline`: The outline colour round a pixel silhouette.
- `tones`: Flat illustration tones, from dry to wet; `chartTones` supplies data text colours.
- `chartTones`: Five data text colours: the ones the palette gives, as given; else five hues a fifth of the wheel apart from the highlight's, all at one tone (CIE L*, ui_core's `RawHct`): dark in light mode, light in dark mode, so each reads as well as the next on every plot and panel background.
- `illustration`: The text colours the pixel sky, its weather and what stands under it draw with.

## `RetroDesktopSpacing`: `RetroDesktopSpacing.s12`

- `px`: One whole pixel, a bevel's or a rule's width.
- `s2`: 2 px, the grid's step.
- `s4`: 4 px.
- `s6`: 6 px.
- `s8`: 8 px.
- `s10`: 10 px.
- `s12`: 12 px.
- `s14`: 14 px.
- `s16`: 16 px.
- `s18`: 18 px.
- `s20`: 20 px.
- `s24`: 24 px.
- `s32`: 32 px.
- `s40`: 40 px.

## `RetroDesktopTone`: `RetroDesktopTone.warning`

- `info`: General information.
- `success`: A completed operation.
- `warning`: Something that needs attention.
- `danger`: A failure or destructive consequence.

## `RetroDesktopGlyphs`: `Icon(RetroDesktopGlyphs.folder)`

`roles`, `folder`, `add`, `alarmClock`, `arrowLeft`, `arrowRight`, `back`, `bell`, `book`, `calendar`, `calendarDays`, `camera`, `check`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronUp`, `circleAlert`, `circleCheck`, `clear`, `clock`, `close`, `cloud`, `cloudCheck`, `cloudRain`, `collapse`, `contacts`, `danger`, `delete`, `devices`, `email`, `expand`, `external`, `eye`, `eyeOff`, `fileText`, `forward`, `hammer`, `hide`, `hourglass`, `inbox`, `info`, `key`, `listChecks`, `location`, `lock`, `menu`, `microphone`, `minus`, `more`, `notebook`, `notifications`, `open`, `pending`, `person`, `phone`, `photos`, `plus`, `refresh`, `remove`, `search`, `send`, `settings`, `share`, `show`, `signOut`, `success`, `sunrise`, `tag`, `time`, `triangleAlert`, `upload`, `user`, `verified`, `warning`, `wind`, `x`
