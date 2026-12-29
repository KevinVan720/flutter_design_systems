# Figures and files

## `RetroDesktopStats`

Three or four figures in a row.

`RetroDesktopStats(stats, …)`

- `List<(String, String, String?)> stats`: The statistics displayed in order.
- `bool etched = true`: An etched line above them.

## `RetroDesktopFigureHero`

The one figure a page is about, with what it means.

`RetroDesktopFigureHero(…)`

- `required String value`: The current value to display or edit.
- `required Widget title`: The heading displayed above the content.
- `Widget? unit`: The unit shown beside the value.
- `Widget? subtitle`: Supporting text shown with the main content.
- `List<(String, String, String?)> reads = const []`: The readings displayed in order.
- `String? summary`: An optional accessible summary in place of the generated one.

## `RetroDesktopDayBars`

A few days as hatched bars, the figure on top of each.

`RetroDesktopDayBars(…)`

- `required List<double> values`: The values plotted in their supplied order.
- `required List<String> labels`: Labels corresponding to the supplied data positions.
- `double? limit`: The boundary used to scale the plotted values.
- `double? max`: The maximum value used to scale the plot.
- `String? semanticLabel`: The chart's name for a screen reader, and what its values are of.
- `String? semanticSummary`: What a screen reader hears after the name: the chart's gist, with the limit when there is one ("Limit 50"), as the dashed line shows it.
- `bool showTableToggle = false`: Whether a disclosure under the chart shows the values as a table.
- `String? labelHeader`: The table's first column header (the labels); null leaves it blank.

## `RetroDesktopThumbGauge`

How much of a whole, as the thumb of a scroll bar.

`RetroDesktopThumbGauge(…)`

- `required double share`: The proportion represented by this part.

## `RetroDesktopFolderGrid`

Folders as icons.

`RetroDesktopFolderGrid(…)`

- `required List<RetroDesktopFolder> items`: The items displayed in their supplied order.

## `RetroDesktopFileGrid`

Files as icons.

`RetroDesktopFileGrid(…)`

- `required List<RetroDesktopFile> items`: The items displayed in their supplied order.

## `RetroDesktopTreeBars`

What takes the space: a tree with a bar for each share.

`RetroDesktopTreeBars(…)`

- `required List<RetroDesktopTreeRow> rows`: The rows displayed in order.
- `Widget? totalName`: The label describing the total.
- `String? total`: The total value displayed after the items.
- `String? semanticLabel`: What the tree shows ("Disk use"), said first; a screen reader then hears the total and each row as it is picked: its name, its figure and its share.
- `RawChartInteraction interaction = RawChartInteraction.tapOnly`: Which touches and clicks pick a row.

## Its pieces

`RetroDesktopFile(name, …)`

- `String name`: The name identifying this item.
- `required String kind`: The visual category used to draw this item.
- `String? subtitle`: Supporting text shown with the main content.
- `Widget? art`: Any app-supplied image or drawing; the fallback is a file glyph.
- `bool selected = false`: Whether the part represents the current selection.
- `VoidCallback? onPressed`

`RetroDesktopFolder(name, …)`

- `String name`: The name identifying this item.
- `Widget? icon`: The glyph shown with the content.
- `Widget? art`: Any app-supplied image or drawing; the fallback is a folder glyph.
- `String? subtitle`: Supporting text shown with the main content.
- `bool selected = false`: Whether the part represents the current selection.
- `VoidCallback? onPressed`

`RetroDesktopTreeRow(name, value, …)`

- `String name`: The name identifying this item.
- `String value`: The current value to display or edit.
- `required double share`: Of the whole, 0 to 1.
- `int level = 0`: The indentation level of this tree item.
- `bool? isExpanded`: Whether the row is open: a triangle pointing down, or right when false; null draws none.
