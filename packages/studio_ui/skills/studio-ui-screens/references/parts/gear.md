# Gear

## `StudioDisplay`

A pane of glass set into the metal, for what people read.

`StudioDisplay(…)`

- `required Widget child`: What is read on it.
- `EdgeInsetsGeometry? padding`: Round `child`; 16 all round when null.
- `VoidCallback? onTap`: What a press does, when it is a card.
- `bool readout = false`: Whether it is a readout window's glass: lit from behind in light mode, dark in dark mode.
- `String? semanticLabel`: What a screen reader calls it when it is pressable.

## `StudioReadout`

A figure in a lit window: a time, a level, a count.

`StudioReadout(text, …)`

- `String text`: The figures.
- `Widget? unit`: A small unit after them (`%`, `dB`).
- `Color? color`: Their light; the style's `foreground`, else the theme's `StudioColors.readoutLit`, when null.
- `double minWidth = 0`: The least width of the window, so a changing figure keeps its frame.
- `String? semanticsLabel`: What a screen reader says in place of the figures.

## `StudioTransportKey`

A large round key: play, pause, record.

`StudioTransportKey(…)`

- `required Widget icon`: Its glyph.
- `required String tooltip`: What it does: shown in a `StudioTooltip` over the key, and its name to a screen reader.
- `required VoidCallback? onPressed`: What a press does; null disables it.
- `bool lit = false`: Whether it is lit: playing, or recording.
- `bool record = false`: Whether it is the record key, with its red lamp.
- `double size = 64`: Its diameter.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `StudioLamp`

A small light for a state, with a word beside it.

`StudioLamp(…)`

- `required bool on`: Whether it is lit.
- `Color? color`: Its light; the style's `fill`, else the theme's indicator, when null.
- `double size = StudioMetrics.lampSize`: Its diameter.

## `StudioLampRing`

A ring of small lamps for a part of a whole.

`StudioLampRing(…)`

- `required double lit`: How far round it is lit, 0 to 1.
- `double size = 32`: Its diameter.
- `int lamps = 10`: How many lamps round it.
- `String? semanticLabel`: What a screen reader calls it.

## `StudioLegend`

A short printed word over a control.

`StudioLegend(text, …)`

- `Widget text`: The text, written in sentence case: a `Text` is set in the legend's capitals; any other widget is laid out as given in the legend's style.
- `Color? color`: Their text colour; the style's `foreground`, else the theme's muted legend, when null.
- `int? maxLines = 1`: The most lines it takes, cut with an ellipsis past them; null wraps it onto as many as its text needs.
