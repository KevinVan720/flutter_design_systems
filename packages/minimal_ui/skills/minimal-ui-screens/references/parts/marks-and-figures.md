# Marks and figures

## `MinimalStatRow`

Figures beside each other, equally high.

`MinimalStatRow(…)`

- `required List<Widget> children`: The figures, start to end.

`MinimalStatRow.joined(…)`: A back office's headline numbers as ONE instrument: two to four `MinimalStat` cells in a single hairline strip on the background, divided by hairlines.

## `MinimalStatusBadge`

A small bordered word with a dot: how one record stands.

`MinimalStatusBadge(label, …)`

- `Widget label`: What it says; a `MinimalStatusBadge.status` says its `status`'s name.
- `MinimalTone tone = MinimalTone.neutral`: Its dot's tone.
- `bool dot = true`: Lead with the tone's dot.

`MinimalStatusBadge.status(…)`: A badge for a `MinimalTaskStatus`, in its tone, saying its name in the app's words (`MinimalTaskStatus.labelIn`). Also takes `MinimalTaskStatus status`. Without `label`, `tone`, `dot`.

## `MinimalPriorityIcon`

How pressing a piece of work is, as three bars.

`MinimalPriorityIcon(priority, …)`

- `MinimalPriority priority`: The priority it shows.
- `double? size`: Its size; null takes the style's `iconSize`, else 16.
- `VoidCallback? onPressed`: Makes the glyph a control; null leaves it a mark.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `MinimalSegmentBar`

A count out of a small whole.

`MinimalSegmentBar(…)`

- `required int value`: How many units are filled; clamped to `total`.
- `required int total`: How many units the whole has.
- `MinimalTone tone = MinimalTone.success`: The filled segments' colour.
- `String? label`: The noun after the figure (`kept`, `done`); null draws the bar alone.
- `double? labelWidth`: The width of the figure and its noun, grown with the text scale as the text grows: the text stands at its start, and longer ones keep their own width.
- `bool showPercent = false`: End with the mono percentage.
- `String? semanticLabel`: What a screen reader announces; null composes `3 of 5 kept`.

## `MinimalFormat`

Money, days and times as the reader's language writes them.

## Its pieces

`MinimalPriority`: `urgent`, `high`, `medium`, `low`, `none`

`MinimalTaskStatus`: `backlog`, `todo`, `active`, `done`, `paused`, `cancelled`

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`
