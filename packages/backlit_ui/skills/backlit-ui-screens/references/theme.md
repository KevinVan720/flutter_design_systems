# Colours, text styles, distances, icons

`theme` is `BacklitTheme.of(context)`.

## `BacklitTextTheme`: `theme.textTheme.secondary`

- `typeface`: The face every style is set in.
- `display`: A figure shown large: a running clock.
- `headline`: A page's name.
- `title`: A dialog's or a large panel's title.
- `heading`: A section's name.
- `body`: Words in a row, a field, a list.
- `bodyStrong`: A row's first line.
- `reading`: Longer text.
- `secondary`: A second line, a field's label, a hint.
- `label`: The words of a control.
- `caption`: The smallest words: a tab bar's, a chart's.

## `BacklitColors`: `theme.colors.inkMuted`

- `brightness`: Light or dark.
- `wall`: The page, which light falls on.
- `panel`: A card, a menu, a dialog.
- `raised`: A button, a chosen segment, a place in a sidebar, an avatar.
- `raisedOver`: `raised` under a pointer or a press, where there is no light to say it.
- `open`: The dark inside an opening: a field, a track, an empty checkbox.
- `rim`: The line round a small opening with nothing in it: an empty checkbox, a switch that is off.
- `eclipse`: The main button.
- `eclipseOver`: `eclipse` under a pointer or a press, where there is no light to say it.
- `knob`: A knob while its switch is off.
- `value`: What fills an opening where there is no light.
- `ink`: Words.
- `inkMuted`: Second lines, labels, what is not chosen.
- `inkFaint`: Hints.
- `inkOff`: The words of a part that is off.
- `onEclipse`: Words on the main button.
- `onLight`: A tick on an opening full of light.
- `onValue`: A tick on an opening filled with `value`.
- `danger`: The words that say what is wrong, and those of an action that destroys something.
- `success`: What went well: an icon, a tag or a state in words.
- `warning`: What needs a look before it goes wrong.
- `rule`: A line between rows.
- `veil`: What dims the page under a menu.
- `scrim`: What dims the page under a dialog.
- `isDark`: Whether this is the dark look.
- `strong`: These colours for someone who asks their system for more contrast: second lines, hints and lines come close to the `ink`, and the colours that say something go part of the way.

## `BacklitLamps`: `BacklitLamps.reef`

- `daylight`: Warm above and cool below, as a window and a lamp together: the package's own.
- `ember`: Two warm ones.
- `reef`: Green and blue.
- `dusk`: Rose and violet.
- `citrus`: Yellow and lime.
- `moon`: White, without a hue.
- `danger`: Red: what is wrong, and an action that destroys something.
- `success`: Green: what went well.
- `lerp(a, b, t)`: Between `a` and `b`.

## `BacklitTone`: `BacklitTone.success`

- `neutral`: Nothing more: the walls and the ink.
- `success`: It went well.
- `warning`: It needs a look.
- `danger`: It is wrong, or destroys something.

## `BacklitIcons`: `BacklitIcon(BacklitIcons.play)`

- `home`: A house.
- `chat`: A speech bubble.
- `settings`: Two sliders.
- `grid`: Four tiles.
- `add`: A plus.
- `remove`: A minus.
- `close`: A cross.
- `check`: A tick.
- `stop`: A filled square with round corners.
- `play`: A triangle that points on.
- `pause`: Two bars: hold what plays.
- `swap`: Two arrows that pass each other.
- `chevronDown`: A chevron down.
- `chevronUp`: A chevron up.
- `chevronEnd`: A chevron toward the end of a line.
- `chevronStart`: A chevron toward the start of a line.
- `sortable`: Two chevrons apart: a column that can be sorted.
- `back`: An arrow back.
- `forward`: An arrow on.
- `arrowUp`: An arrow up.
- `arrowDown`: An arrow down.
- `microphone`: A microphone.
- `timer`: A stopwatch.
- `clock`: A clock.
- `calendar`: A calendar page.
- `search`: A magnifying glass.
- `more`: Three dots in a row.
- `menu`: Three lines.
- `info`: An i in a ring.
- `success`: A tick in a ring.
- `warning`: An exclamation mark in a triangle.
- `error`: An exclamation mark in a ring.
- `clear`: A cross in a ring.
- `reveal`: An open eye.
- `conceal`: A struck-out eye.
- `bell`: A bell.
- `user`: A person.
- `folder`: A folder.
- `chart`: Columns.
- `edit`: A pen.
- `trash`: A bin.
- `copy`: Two sheets.
- `upload`: An arrow out of a tray.
- `dragHandle`: Six dots: a row that can be moved.
- `busy`: Three quarters of a ring.
- `picture`: A picture.
- `star`: A star, for a rating.
- `pipette`: A pipette, to take a colour from the screen.
- `attach`: A paper clip, for a file with a message.
