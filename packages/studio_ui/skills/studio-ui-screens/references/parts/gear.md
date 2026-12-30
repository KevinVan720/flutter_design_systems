# Gear

## `StudioDisplay`

A pane of glass set into the metal, for what people read.

`StudioDisplay(…)`

- `required Widget child`: The content.
- `EdgeInsetsGeometry? padding`: The space round `child`; null is 16 on all sides.
- `VoidCallback? onTap`: Called when pressed; null makes a card that can't be.
- `bool readout = false`: Whether it has the surface of a number display, in a tint of the accent colour in light mode and dark in dark mode.
- `String? semanticLabel`: The name for a screen reader, which reads it in place of the content when the card can be pressed.

## `StudioReadout`

A figure in a lit window: a time, a level, a count.

`StudioReadout(text, …)`

- `String text`: The number.
- `Widget? unit`: A small unit after the number, as `%` or `dB`.
- `Color? color`: The colour of the number; null uses `foregroundColor` of the style, or `StudioColors.readoutLit`.
- `double minWidth = 0`: The least width, so that the display keeps its size while the number changes.
- `String? semanticsLabel`: The text for a screen reader, in place of `text`.

## `StudioTransportKey`

A large round key: play, pause, record.

`StudioTransportKey(…)`

- `required Widget icon`: The icon.
- `required String tooltip`: What it does, for its `StudioTooltip` and a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool lit = false`: Whether it is on, as while it plays or records.
- `bool record = false`: Whether it is a button to record, with a red light.
- `double size = 64`: The diameter.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `StudioLamp`

A small light for a state, with a word beside it.

`StudioLamp(…)`

- `required bool on`: Whether it is on.
- `Color? color`: The colour of its light; null uses `backgroundColor` of the style, or the accent colour.
- `double size = StudioMetrics.lampSize`: The diameter.

## `StudioLampRing`

A ring of small lamps for a part of a whole.

`StudioLampRing(…)`

- `required double lit`: How far it is lit, from 0 to 1.
- `double size = 32`: The diameter.
- `int lamps = 10`: How many lights it has.
- `String? semanticLabel`: The name for a screen reader.

## `StudioLegend`

A short printed word over a control.

`StudioLegend(text, …)`

- `Widget text`: The text, as "Audio quality".
- `Color? color`: The colour; null uses `foregroundColor` of the style, or the theme's.
- `int? maxLines = 1`: How many lines it has at most, with an ellipsis after them; null sets no limit.
