# Colours, text styles, distances, icons

`theme` is `ComicTheme.of(context)`.

## `ComicTextTheme`: `theme.type.small`

- `typeface`: Font families and scale used by every generated style.
- `hero`: The hero text role.
- `section`: The section text role.
- `panel`: The panel text role.
- `question`: The question text role.
- `item`: The item text role.
- `button`: The button text role.
- `buttonSmall`: The buttonSmall text role.
- `body`: The body text role.
- `title`: The title text role.
- `meta`: The meta text role.
- `small`: The small text role.
- `label`: The label text role.
- `balloon`: The balloon text role.
- `data`: The data text role.
- `colors`: The palette used by the component.
- `desk`: Whether the layout uses its expanded form.

## `ComicColors`: `theme.colors.shade`

- `scrim`: The colour of the Ben-Day screen over the page behind an open surface, its alpha the share of the page the dots cover, a quarter.
- `tones`: Semantic status colours on the current panel background.
- `status`: Custom semantic colours; null uses the appearance defaults.
- `brightness`: Whether these colours are for a light page or a dark one, as `ThemeData.brightness`.
- `background`: The page's background: newsprint in light mode, the black gutter in dark mode.
- `card`: A panel's fill.
- `inset`: A quiet well inside a panel.
- `outline`: The contour.
- `text`: Words on a panel.
- `textSecondary`: Quieter words on a panel.
- `divider`: The hairline between rows.
- `caption`: The narrator's lamp: captions, the hero burst, today, the leader.
- `onCaption`: The letters on `caption`.
- `primary`: You, and the thing to press: the fill.
- `onPrimary`: The letters on `primary`.
- `primaryText`: `primary`'s meaning as words on a panel.
- `currentUserBackground`: The pale background of the current user's own items (a sent message, your row).
- `primaryLargeText`: You, as big lettering: stays lit on dots, where `primaryText` gives way to the colour.
- `shade`: The group and the halftone: bars, links, the cover.
- `onShade`: The letters on `shade`.
- `shadeText`: `shade`'s meaning as words on a panel.
- `shadeTint`: The pale background of a dotted panel, in `shade`'s hue.
- `drama`: Drama: the burst's back plate and sound effects.
- `paper`: Balloons, corner boxes, stamps: paper at any hour.
- `onPaper`: The text on `paper`.
- `onPaperSecondary`: Quieter words on `paper`.
- `control`: A control's fill (paper in dark mode, the light thing).
- `hint`: The text waiting in an empty field.
- `track`: An empty bar's background.
- `inactive`: A mark not lit: a step not reached, a cell not begun.
- `series`: A chart's own colours, in order: a pie's slices and its key.
- `dotTint`: The dots of a shaded panel.
- `lampDot`: The drama's dots where they stand on the lamp: a lead bar's fill, the month that's now.
- `cover`: The cover's background.
- `coverRay`: The cover's action lines.
- `coverDot`: The cover's first halftone.
- `coverDotSecondary`: The cover's second halftone.
- `head`: A small head's fill and ring, plain and yours; a monogram's other two fills.
- `headRing`: A small head's fill and ring, plain and yours; a monogram's other two fills.
- `currentUserHead`: A small head's fill and ring, plain and yours; a monogram's other two fills.
- `currentUserHeadRing`: A small head's fill and ring, plain and yours; a monogram's other two fills.
- `monogramSecondary`: A small head's fill and ring, plain and yours; a monogram's other two fills.
- `monogramTertiary`: A small head's fill and ring, plain and yours; a monogram's other two fills.
- `art1`: The first art background behind a drawing.
- `art2`: The second art background behind a drawing.
- `art3`: The third art background behind a drawing.
- `art4`: The fourth art background behind a drawing.
- `artDot`: The dots laid over the first three art backgrounds.
- `art4Dot`: The dots laid over `art4`.
- `darkModeLine`: A loose line that must read on a dark background: the contour in light mode, the light colour in dark mode.
- `sky`: The scene's sky colour.
- `window`: The scene's window colour.
- `check`: The check-mark colour used by the drawing.
- `ray`: The ray colour used by the drawing.
- `scene`: The colours a drawing prints in beside the roles (a scene's sun, hills and lake, a kitchen's smoke, wood and chili): an app's own art reads them, as the example's illustrations do, so its drawings print in the same run as its parts.

## `ComicSpace`: `ComicSpace.gap`

- `hair`: 1: a hairline's nudge.
- `fine`: 2: a mark's breath against its neighbour.
- `nib`: 3: a pen nib, the step between a border and what it holds.
- `tight`: 4: words against their glyph, a tag's inset.
- `close`: 8: a label over its field, chips beside each other.
- `near`: 12: a part's inset, items in a list.
- `gap`: 16: a panel's inset, fields side by side.
- `wide`: 20: fields down a form.
- `room`: 24: a raised panel's inset, a desktop page's top.
- `tier`: 32: sections down a page, a desktop page's margin.
- `spread`: 40: around an empty state, columns apart.

## `ComicSpeaker`: `ComicSpeaker.narrator`

- `narrator`: The narrator's caption fill (`ComicColors.caption`).
- `fact`: A full-colour label: the contour's colour, lettered in paper, in light mode and in dark mode (a light control in dark mode read as plain paper).
- `currentUser`: Yours: the act's fill (`ComicColors.primary`).
- `group`: The group's colour (`ComicColors.shade`).
- `plain`: Plain paper and its reading colour.

## `ComicTone`: `ComicTone.success`

- `info`: Information.
- `success`: A successful result.
- `warning`: Something needs attention.
- `danger`: A destructive action or error.

## `ComicGlyphs`: `Icon(ComicGlyphs.star)`

`roles`, `add`, `arrowLeft`, `arrowRight`, `back`, `bell`, `book`, `bookmark`, `calendar`, `camera`, `check`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronUp`, `circleCheck`, `clear`, `close`, `contacts`, `danger`, `delete`, `devices`, `edit`, `email`, `external`, `forward`, `heart`, `hide`, `house`, `info`, `key`, `location`, `lock`, `mapPin`, `microphone`, `minus`, `more`, `notifications`, `octagonAlert`, `open`, `pending`, `person`, `phone`, `photos`, `plus`, `refresh`, `remove`, `search`, `send`, `sendHorizontal`, `settings`, `share`, `share2`, `show`, `signOut`, `star`, `success`, `time`, `trash2`, `triangleAlert`, `upload`, `verified`, `warning`, `x`
