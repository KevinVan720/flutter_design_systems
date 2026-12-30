# Colours, text styles, distances, icons

`theme` is `ComicTheme.of(context)`.

## `ComicTextTheme`: `theme.type.small`

- `typeface`: The fonts.
- `hero`: The largest title.
- `section`: The title of a section on the page's background.
- `panel`: The title of a panel.
- `question`: A question.
- `item`: The title of an item in a row of panels.
- `button`: The label of a button.
- `buttonSmall`: The label of a small button.
- `body`: Normal text.
- `title`: The title of a row.
- `meta`: Quieter text beside a title.
- `small`: Quieter text below something.
- `label`: A small label.
- `balloon`: The text in a balloon.
- `data`: A small number.
- `colors`: The colours of the text.
- `desk`: Whether the styles are for a desktop.

## `ComicColors`: `theme.colors.shade`

- `scrim`: The colour of the dots over the page behind a dialog.
- `tones`: The colours for information, success, a warning and danger.
- `status`: Your own colours for `tones`; Comic's when null.
- `brightness`: Light or dark.
- `background`: The background of the page.
- `card`: The background of panels, cards, dialogs and menus.
- `inset`: The background of a quieter area inside a panel.
- `outline`: The outline of panels and controls.
- `text`: The colour of text and icons.
- `textSecondary`: The colour of quieter text.
- `divider`: The line between rows.
- `caption`: The yellow of captions, of today and of the first in a list.
- `onCaption`: Text on `caption`.
- `primary`: The accent colour: the main button, and what is selected.
- `onPrimary`: Text on `primary`.
- `primaryText`: The accent colour for text, such as a link.
- `currentUserBackground`: The background of what belongs to the current user, such as a message they sent.
- `primaryLargeText`: The accent colour for large text.
- `shade`: The second colour: bars, covers and dots.
- `onShade`: Text on `shade`.
- `shadeText`: `shade` for text.
- `shadeTint`: The background of a dotted panel.
- `drama`: The red of bursts and sound effects.
- `paper`: The background of balloons and stamps, light in both modes.
- `onPaper`: Text on `paper`.
- `onPaperSecondary`: Quieter text on `paper`.
- `control`: The background of controls.
- `hint`: The hint in an empty field.
- `track`: The empty part of a progress bar.
- `inactive`: The background of something not reached yet, such as a later step.
- `series`: The colours of a chart's series, in order.
- `dotTint`: The dots of a dotted panel.
- `lampDot`: The dots on `caption`.
- `cover`: The background of a cover.
- `coverRay`: The rays of a cover.
- `coverDot`: The first dots of a cover.
- `coverDotSecondary`: The second dots of a cover.
- `head`: The background and the ring of a small avatar, those of the current user's, and the two other backgrounds for initials.
- `headRing`: The background and the ring of a small avatar, those of the current user's, and the two other backgrounds for initials.
- `currentUserHead`: The background and the ring of a small avatar, those of the current user's, and the two other backgrounds for initials.
- `currentUserHeadRing`: The background and the ring of a small avatar, those of the current user's, and the two other backgrounds for initials.
- `monogramSecondary`: The background and the ring of a small avatar, those of the current user's, and the two other backgrounds for initials.
- `monogramTertiary`: The background and the ring of a small avatar, those of the current user's, and the two other backgrounds for initials.
- `art1`: The first background for a drawing.
- `art2`: The second background for a drawing.
- `art3`: The third background for a drawing.
- `art4`: The fourth background for a drawing.
- `artDot`: The dots on the first three backgrounds for a drawing.
- `art4Dot`: The dots on `art4`.
- `darkModeLine`: A line that shows on any background: `outline` in light mode and a light colour in dark mode.
- `sky`: The sky in a drawing.
- `window`: A window in a drawing.
- `check`: The check mark in a drawing.
- `ray`: The rays in a drawing.
- `scene`: The colours for drawings, such as a sun or a lake.

## `ComicSpace`: `ComicSpace.gap`

- `hair`: 1 logical pixel.
- `fine`: 2 logical pixels.
- `nib`: 3 logical pixels.
- `tight`: 4, such as between an icon and its label.
- `close`: 8, such as between a label and its field.
- `near`: 12, such as between the items of a list.
- `gap`: 16, such as inside a panel.
- `wide`: 20, such as between the fields of a form.
- `room`: 24, such as inside a dialog.
- `tier`: 32, such as between the sections of a page.
- `spread`: 40, such as around the message of an empty page.

## `ComicSpeaker`: `ComicSpeaker.narrator`

- `narrator`: The story itself: the colour of captions, `ComicColors.caption`.
- `fact`: A fact: a dark label with light text.
- `currentUser`: The current user: the accent colour, `ComicColors.primary`.
- `group`: The group: the second colour, `ComicColors.shade`.
- `plain`: Nobody: plain paper.

## `ComicTone`: `ComicTone.success`

- `info`: Information.
- `success`: Success.
- `warning`: A warning.
- `danger`: An error, or something that destroys data.

## `ComicGlyphs`: `Icon(ComicGlyphs.star)`

`roles`, `add`, `arrowLeft`, `arrowRight`, `back`, `bell`, `book`, `bookmark`, `calendar`, `camera`, `check`, `chevronDown`, `chevronLeft`, `chevronRight`, `chevronUp`, `circleCheck`, `clear`, `close`, `contacts`, `danger`, `delete`, `devices`, `edit`, `email`, `external`, `forward`, `heart`, `hide`, `house`, `info`, `key`, `location`, `lock`, `mapPin`, `microphone`, `minus`, `more`, `notifications`, `octagonAlert`, `open`, `pending`, `person`, `phone`, `photos`, `plus`, `refresh`, `remove`, `search`, `send`, `sendHorizontal`, `settings`, `share`, `share2`, `show`, `signOut`, `star`, `success`, `time`, `trash2`, `triangleAlert`, `upload`, `verified`, `warning`, `x`
