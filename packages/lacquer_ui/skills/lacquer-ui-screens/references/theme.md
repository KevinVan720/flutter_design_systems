# Colours, text styles, distances, icons

`theme` is `LacquerTheme.of(context)`.

## `LacquerTextTheme`: `theme.textTheme.secondary`

- `typeface`: The text's typeface (`body`, `secondary`, `label`, `button`) and its capitals' height, which `LacquerTheme` gives the parts through a `RawTypefaceScope`.
- `displayTypeface`: The titles' and the amounts' typeface (`display`, `title`, `heading`, `figure`).
- `display`: A screen's name over its content.
- `title`: A bar's title, a dialog's title.
- `heading`: A card's heading.
- `body`: Body text.
- `secondary`: Second text.
- `label`: Tracked capitals over a section, a field and a table (set upper case by the part).
- `button`: A button's and a chip's tracked capitals (set upper case by the part).
- `figure`: An amount.
- `untracked`: These styles with no tracking: how Lacquer sets text right to left, where a script's letters (Arabic's) join.

## `LacquerColors`: `theme.colors.textMuted`

- `brightness`: Dark or light.
- `background`: The page: the lacquer itself.
- `surface`: A card's, a list's and a bar's lacquer.
- `raised`: A dialog's, a sheet's, a menu's and a toast's lacquer, a step up.
- `sunk`: The sunk well of a field, a checkbox and a switch's track.
- `line`: A hairline between rows.
- `lineStrong`: An empty control's border, clear on its lacquer.
- `text`: The colour of text.
- `textMuted`: The colour of secondary text: a row's detail, a field's hint.
- `textDisabled`: The text colour of a part that is off.
- `disabled`: The surface of a part that is off.
- `accent`: Brass as text and marks on `background` (a text button, a current tab).
- `metal`: The brass inlaid in the lacquer: lines, stringing, knobs and rules, and in dark mode the main action's fill.
- `lacquer`: The lacquer that marks a choice: the selected tab's plaque, the chosen radio's cabochon, and in light mode the main action's fill.
- `onLacquer`: Text on `lacquer`.
- `info`: News.
- `success`: Done.
- `warning`: Take care.
- `danger`: A loss and an error's text.
- `onDanger`: Text on `danger`.
- `onMetal`: Text on a brass fill (the primary button, a chosen chip): a deep brown in dark mode and an ivory in light mode unless one is given.
- `lineOnLacquer`: The line on `lacquer` (a chosen tab's arch, a chosen segment's pins): the one given, else the light brass in dark mode and the text's colour on lacquer in light mode.
- `textOutsideMonth`: A neighbouring month's day in a calendar: a quiet text colour of its own, `textDisabled` unless one is given.
- `metalLight`: The brass fill's lit top.
- `metalDark`: The brass fill's shaded foot.
- `inlay`: The slim brass line inlaid 3 px inside a lacquer part.
- `inlayOnMetal`: The slim line inlaid 3 px inside a brass part: deep lacquer in dark mode; in light mode, where the brass is deep, the light text's colour, so it reads across the fill as the text does.
- `focusOverlay`: The polish a focused field lays in its well: a quiet state layer, faint by design (the field's inlaid trim carries the contrast).
- `chosen`: The fill a chosen row stands on: a step up from the lacquer in dark mode, a step down from it in light mode, so an eggshell monogram on it always reads against it.
- `eggshell`: Eggshell ivory: the mosaic band at a card's foot and a chosen row's monogram tile.
- `eggshellMosaic`: The eggshell mosaic's darker pieces and the dark joints between them.
- `shagreen`: Shagreen (galuchat): a switch that is on, its dots a shade lighter.
- `ebony`: Macassar ebony: a switch that is off, the band under the app bar.
- `ebonyGrain`: The ebony's grain, a shade lighter than `ebony`.
- `seal`: The vermilion seal set at a field's end on an error.
- `stone`: The chosen radio's cabochon, cut from `lacquer`: its light and dark.
- `dangerFill`: A destructive button's fill and text: oxblood, in light mode deeper than the lacquer a main action wears, so Remove never reads as Save.
- `scrim`: The veil under a dialog or a sheet.
- `sheen`: The glint across a large surface's top.

## `LacquerSpacing`: `LacquerSpacing.large`

- `hairline`: 2 px: the finest step.
- `tight`: 4 px: between the places in a side column.
- `small`: 8 px: between buttons in a row.
- `medium`: 12 px: between a mark and its text.
- `regular`: 16 px: a phone's page margin.
- `large`: 24 px: a tablet's page margin; a page's top, under its app bar or none; between fields in a form.
- `extraLarge`: 32 px: between groups on a page; a desk's page margin.
- `huge`: 48 px: under a scrolling page's last part.
- `pageMargin(width)`: A page's margin at `width`: 16 on a phone, 24 on a tablet, 32 on a desktop.

## `LacquerTone`: `LacquerTone.success`

- `neutral`: Plain, in the page's quieter text colour.
- `info`: News, in progress.
- `success`: Done.
- `warning`: Take care.
- `danger`: Wrong, late.
