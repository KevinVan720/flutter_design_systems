# Tools and work

## `SpectrumActionButton`

A tool: words, an icon or both in a square box.

`SpectrumActionButton(…)`

- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `required Widget child`: The words; null for one that holds an icon alone.
- `VoidCallback? onLongPress`: Called on a long press; a small triangle in the corner says that there is more.
- `Widget? icon`: An icon before them.
- `bool? quiet`: Whether it shows its box only while it is used; its group's when null, and false outside one.
- `SpectrumSize? size`: How large it is; its group's when null, and medium outside one.
- `SpectrumStaticColor? staticColor`: Its colour on a picture or a coloured ground; its group's when null.
- `bool pending = false`: Whether its work goes on.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`SpectrumActionButton.icon(…)`: A tool that holds one icon. Without `child`.

## `SpectrumToggleButton`

A tool that is on or off.

`SpectrumToggleButton(…)`

- `required bool isSelected`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with what it becomes; null turns it off for good.
- `required Widget child`: The words; null for one that holds an icon alone.
- `Widget? icon`: An icon before them.
- `bool? quiet`: Whether it shows its box only while it is on or used; its group's when null.
- `bool? emphasized`: Whether it is in the accent while it is on; its group's when null.
- `SpectrumSize? size`: How large it is; its group's when null, and medium outside one.
- `SpectrumStaticColor? staticColor`: Its colour on a picture or a coloured ground; its group's when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: What a screen reader reads instead of the text.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`SpectrumToggleButton.icon(…)`: One that holds an icon alone. Without `child`.

## `SpectrumActionBar`

What can be done with the rows that are chosen, over the foot of a list or a table.

`SpectrumActionBar(…)`

- `required int count`: How many rows are chosen; the bar is gone at 0.
- `required String Function(int) label`: Says how many there are.
- `required VoidCallback onClear`: Lets the rows go.
- `List<Widget> actions = const []`: Quiet buttons at its end; a `SpectrumActionButton` each.
- `bool emphasized = false`: Whether it is dark on a light page, and light on a dark one: for a bar that should not be missed.
- `String? clearLabel`: What a screen reader calls the cross; the localized "Close" when null.
- `required Widget child`: The table or the list it lies over.

## `SpectrumStatusLight`

A coloured dot before a word, for how something stands.

`SpectrumStatusLight(…)`

- `required Widget child`: The word.
- `SpectrumTone tone = SpectrumTone.neutral`: What the dot says; a neutral one has grey words.
- `SpectrumHue? hue`: A colour that says nothing but which kind it is, in place of `tone`.
- `SpectrumSize size = SpectrumSize.m`: How large it is.

## `SpectrumTagGroup`

Several tags that belong together.

`SpectrumTagGroup(…)`

- `required List<Widget> children`: The tags.
- `String? labelText`: Their name.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text under it, shown instead of `helperText`.
- `Widget? action`: What stands after the last tag: a quiet button that clears them all.
- `String? emptyText`: Words in their place while there are none.
- `SpectrumSize? size`: How large the words round them are; the form's size when null, and medium outside one.

## `SpectrumSelectBoxes`

Large boxes with a picture, to choose one of a few things.

`SpectrumSelectBoxes<T>(…)`

- `required List<SpectrumSelectBox<T>> boxes`: The boxes, in order.
- `required T? value`: The one chosen.
- `required ValueChanged<T>? onChanged`: Called with the choice made; null turns them off.
- `Axis direction = Axis.vertical`: The picture over the name, or before it with the description under the name.
- `String? semanticLabel`: The name for a screen reader.

`SpectrumSelectBoxes<T>.multiple(…)`: The boxes `boxes`, of which several can be chosen. Also takes `required Set<T> selected`, `required ValueChanged<Set<T>>? onSelectionChanged`. Without `value`, `onChanged`.

## `SpectrumContextualHelp`

A small sign beside a name, with a few words about it.

`SpectrumContextualHelp(…)`

- `required Widget title`: The title.
- `required Widget message`: The words under it.
- `Widget? footer`: What stands under them: a `SpectrumLink` that leads on.
- `bool isInfo = false`: Whether the sign is an i, for something to know, and not a question mark.
- `SpectrumSize size = SpectrumSize.xs`: How large the sign's button is.
- `String? semanticLabel`: What a screen reader calls the button; "Help" in your words.

## Its pieces

`SpectrumHue`: `blue`, `brown`, `celery`, `chartreuse`, `cinnamon`, `cyan`, `fuchsia`, `green`, `indigo`, `magenta`, `orange`, `pink`, `purple`, `red`, `seafoam`, `silver`, `turquoise`, `yellow`

`SpectrumSelectBox<T>(…)`

- `required T value`: What it chooses.
- `required String label`: Its name.
- `String? description`: A line under the name; it shows where the boxes lie on their side.
- `Widget? illustration`: A picture, a `SpectrumIllustration`; 48 wide.
- `bool enabled = true`: Whether it can be chosen.

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

`SpectrumTone`: `neutral`, `informative`, `positive`, `notice`, `negative`
