# Colours, text styles, distances, icons

`theme` is `CyberdeckTheme.of(context)`.

## `CyberdeckTextTheme`: `theme.textTheme.secondary`

- `lettering`: How the capitals' styles are lettered: `CyberdeckLettering.capitals` tells the parts whether to case their labels.
- `typeface`: The surface the styles are set in (`saira` by default): its family, its fallbacks, and its capitals' height, which `RawCapCenter` centres a label by.
- `display`: A screen's title on a tablet or a desktop: condensed capitals.
- `title`: A screen's title in a phone's top bar.
- `headline`: A dialog's or a sheet's title; a pane's heading.
- `figure`: The one figure a screen leads with: a balance, a count.
- `heading`: A card's or an object's name, at the body's width.
- `body`: Reading text.
- `bodyStrong`: A row's first line.
- `secondary`: A row's second line, a supporting sentence.
- `label`: A button's label: condensed, tracked capitals.
- `labelSmall`: A small button's or a chip's label.
- `tab`: A tab's label.
- `caption`: A field's label, a label tab's words, a table's head.
- `tag`: A tag's word.
- `nav`: A navigation bar's labels.
- `mono`: A read-out: a code, a time, a count in a fixed width.

## `CyberdeckColors`: `theme.colors.textMuted`

- `brightness`: Dark or light.
- `background`: The page.
- `surface`: A card or a panel on the page.
- `raised`: What lies over the page: a dialog, a sheet, a menu, a toast.
- `well`: A field's base, a switch's track.
- `rule`: A divider between rows, and round a quiet card.
- `edge`: A control's outline: a field, a chip, a switch's track.
- `text`: The text.
- `textMuted`: Supporting words: a row's second line, a field's label.
- `textFaint`: Words that step back: a hint, a disabled part's words.
- `disabled`: A disabled part's surface.
- `scrim`: The veil under a dialog or a sheet.
- `fill`: The fill text colour: the primary action, a selection, a label tab.
- `onFill`: Words and marks on `fill`.
- `fillEdge`: A filled part's edge, and the rule under a label tab or a tab bar: the fill text colour in dark mode; in light mode, where a light fill would vanish on paper, the text colour that holds it.
- `line`: The line text colour: a secondary action's outline, a text field's caret.
- `lineText`: The line text colour as words: a text button, a link.
- `mark`: The mark text colour: a chart's second series.
- `focus`: The keyboard's focus as a block: an outlined button or a chip while pressed.
- `focusMark`: The keyboard focus's marks: the pips, the outline or the brackets (`CyberdeckThemeData.focusIndicator`).
- `focusOnFill`: The focus marks where they fall on a block of the fill text colour (a chosen row, a part on one).
- `onFocus`: Words and marks on a `focus` block.
- `info`: Information.
- `success`: Done, paid, delivered.
- `warning`: Due, delayed, needs a look.
- `danger`: Failed, overdue, a loss.
- `onDanger`: Words on `danger`.

## `CyberdeckSpacing`: `CyberdeckSpacing.large`

- `grid`: The grid.
- `tight`: The least gap.
- `small`: Between a label and its control; between parts in a row.
- `medium`: Inside a compact group.
- `regular`: A card's padding; between the rows of a form.
- `large`: Between groups.
- `extraLarge`: Between sections.
- `huge`: Above a page's first section on a desktop.
- `pageMargin(width)`: A page's margin at `width`: 16 on a phone, 24 on a tablet, 32 on a desktop.

## `CyberdeckTagTone`: `CyberdeckTagTone.success`

- `neutral`: A plain fact: a dash.
- `info`: Information: a hollow square.
- `success`: Done: a solid square.
- `warning`: Needs a look: a solid diamond.
- `danger`: Failed, overdue: a hollow diamond.
- `fill`: Chosen or new: a block of the fill text colour.
