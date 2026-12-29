# Figures and dials

## `NeumorphicFigure`

The one large number of a card.

`NeumorphicFigure(…)`

- `required Widget value`: The main formatted value.
- `Widget? unit`: A unit displayed alongside the value.
- `Widget? delta`: An optional formatted change from a prior value.
- `Widget? icon`: The glyph displayed with the content.

## `NeumorphicStats`

A few small figures, each in a well.

`NeumorphicStats(items, …)`

- `List<NeumorphicStat> items`: The statistics, in display order.
- `double gap = 10`: Space between adjacent children, in logical pixels.
- `double side = 14`: A stat's side padding.

## `NeumorphicDial`

The knob a page is about: something is set on it.

`NeumorphicDial(…)`

- `required double value`: What's set, on `min`..`max`.
- `double min = 0`: What's set, on `min`..`max`.
- `double max = 100`: What's set, on `min`..`max`.
- `double? now`: Where it is now: the scale's long tick.
- `double? step`: A tick every `step`; a heavy, labelled tick every `major`.
- `double? major`: A tick every `step`; a heavy, labelled tick every `major`.
- `String? label`: One or two words over the figure, and its glyph.
- `Widget? labelIcon`: The glyph displayed beside the dial label.
- `required String figure`: The big figure in the dome.
- `String? sub`: A short line under it.
- `String? caption`: A line under the dial: what this will do, and when.
- `String? captionDetail`: A line under the dial: what this will do, and when.
- `VoidCallback? onDecrease`: Called when the decrease key is activated; null disables that key.
- `VoidCallback? onIncrease`: Called when the increase key is activated; null disables that key.
- `bool compact = false`: Whether to use the compact arrangement.

## `NeumorphicSpanDial`

The same dial, counting time.

`NeumorphicSpanDial(…)`

- `required String start`: The formatted start of the time span.
- `required String end`: The formatted end of the time span.
- `required double elapsed`: How far along, of `total`: minutes, or any unit.
- `required double total`: How far along, of `total`: minutes, or any unit.
- `String? tag`: A short line over the figure, in the pigment: the time now.
- `required String figure`: The formatted value to display.
- `String? unit`: Under the figure: 'min left'.
- `String? title`: What the span is, under the dial.
- `String? note`: What the span is, under the dial.
- `Widget? noteMark`: A shape mark before `note`.
- `bool compact = false`: Whether to use the compact arrangement.

## `NeumorphicMiniDial`

The small dial, to show or set one value beside others.

`NeumorphicMiniDial(…)`

- `required double value`: The current value on the dial scale.
- `double min = 0`: The lower bound of the dial scale.
- `double max = 100`: The upper bound of the dial scale.
- `double? now`: An optional reference marker on the dial scale.
- `required String figure`: The formatted value to display.
- `bool live = false`: Whether to emphasize the active state with the pigment colour.
- `double size = 104`: The diameter of the dial face in logical pixels.

## `NeumorphicColumnBars`

A few periods as bars in a well, the current one in the accent.

`NeumorphicColumnBars(…)`

- `required List<double> values`: The height of each column in data units.
- `List<String> labels = const []`: Labels corresponding to the columns.
- `int? now`: The index of the column emphasized as current.
- `double? forecast`: An optional forecast cap above the current column.
- `String? nowLabel`: What the pigment column is, in the key: 'Today'.
- `String? forecastLabel`: What the dashed cap is, in the key.
- `String Function(double)? format`: A gridline's label and a value's words; null writes the number in the locale's digits.
- `String? semanticLabel`: The chart's name for a screen reader, and what its values are of.
- `String? semanticSummary`: What a screen reader hears after the name; null says which column is now and its forecast.
- `bool showTableToggle = false`: Whether a disclosure under the chart shows its values as a table.
- `String? labelHeader`: The table's first column header (the labels); null leaves it blank.

## `NeumorphicShareBars`

How a total splits, a bar for each part.

`NeumorphicShareBars(…)`

- `required List<NeumorphicShare> rows`: The shares, in display order.
- `String? title`: A small head over them.
- `String? semanticLabel`: The rows' name for a screen reader; null: the `title`.
- `String? semanticSummary`: What a screen reader hears after the name: the whole they split.
- `RawChartInteraction interaction = RawChartInteraction.tapOnly`: What a pointer does on the rows: by default a tap picks a row and a drag scrolls the page they stand in.

## `NeumorphicShapeMark`

Three shapes that tell kinds apart without a colour.

`NeumorphicShapeMark(shape, …)`

- `NeumorphicMarkShape shape`: The geometric mark used to distinguish this category.
- `double size = 10`: The square mark size in logical pixels.

## `NeumorphicMonogram`

Initials on a raised cap: a person.

`NeumorphicMonogram(initials, …)`

- `String initials`: The initials shown when no usable image is available.
- `double size = 36`: The surface diameter in logical pixels.
- `bool led = false`: Whether to show the live indicator.

## `NeumorphicLed`

A small lit point: this is on.

`NeumorphicLed(…)`

- `double size = 8`: The indicator diameter in logical pixels.

## Its pieces

`NeumorphicMarkShape`: `solid`, `ring`, `half`

`NeumorphicShare(label, figure, share)`

- `String label`: The text identifying this item or control.
- `String figure`: The formatted value to display.
- `double share`: 0 to 1, of the whole.

`NeumorphicStat(…)`

- `required Widget label`: The text identifying this item or control.
- `required Widget value`: The formatted numeric value.
- `Widget? unit`: A unit displayed alongside the value.
