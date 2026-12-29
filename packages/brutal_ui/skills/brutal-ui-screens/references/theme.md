# Colours, text styles, distances, icons

`theme` is `BrutalTheme.of(context)`.

## `BrutalTextTheme`: `theme.textTheme.secondary`

- `display`: A lead block's figure or headline: 40 px, bold, tight.
- `headline`: A screen's title: 28 px, bold.
- `title`: A block's, a dialog's or a group's title: 20 px, bold.
- `body`: What people read: 16 px.
- `label`: A control's words and a row's title: 16 px, semibold.
- `secondary`: Supporting words: 14 px, in the muted text colour.
- `caption`: Capitals over a group or on a tag: 12 px, bold, tracked.

## `BrutalColors`: `theme.colors.lead`

- `brightness`: Whether these are colours in light or dark mode.
- `paper`: The page.
- `surface`: A surface: a button's, a field's, a block's without a colour.
- `foreground`: Rules, shadows, words, and the fill of a chosen thing.
- `textMuted`: Supporting words: a row's second line, a field's help.
- `disabled`: The rule and words of a control that is off.
- `signal`: The main action's surface.
- `onSignal`: Words and icons on `signal`.
- `danger`: A destructive action's colour, and an error's.
- `onDanger`: Words and icons on `danger`.
- `lead`: The lead block's colour, the block colour a palette makes its own: a screen's one block, a chosen row, a span's days.
- `blue`: A block colour: blue.
- `pink`: A block colour: pink.
- `violet`: A block colour: violet.
- `onBlock`: Words and icons on a block colour.
- `scrim`: What a dialog or a sheet lays over the page.
- `blocks`: The block colours, in the order a part takes them (an avatar picks one by its name): `lead`, `blue`, `pink` and `violet` unless given, and any number when given.
- `focusOnLight`: The keyboard focus mark on a light background (one that takes black words): the signal unless given.
- `focusOnDark`: The keyboard focus mark on a dark background: the signal unless given.

## `BrutalSpacing`: `BrutalSpacing.regular`

- `grid`: The grid every gap, inset and offset stands on.
- `tight`: Inside a control: an icon and its text.
- `small`: Between a label and its field, between lines of one item.
- `medium`: Inside a cell: the space round a tag, a short gap in a row.
- `regular`: A block's and a row's inset, and the page margin on a phone.
- `large`: Between groups, and the page margin on a tablet.
- `extraLarge`: Between sections, and the page margin on a desktop.
- `huge`: Above a page's first heading on a wide screen.
- `pageMargin(width)`: The page margin for a window `width` wide: 16 on a phone, 24 on a tablet, 32 on a desktop.

## `BrutalTagTone`: `BrutalTagTone.strong`

- `plain`: Text colour on the surface, in the rule.
- `strong`: Paper on text colour.
- `signal`: Black on the signal colour.
- `danger`: White on the danger colour (black in dark mode).
