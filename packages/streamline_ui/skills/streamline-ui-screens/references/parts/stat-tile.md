# Stat tile: `StreamlineStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`StreamlineLineChart`](line-chart.md) for how a figure came about.
- [`StreamlineDescriptionList`](description-list.md) for many facts of one thing.
- [`StreamlineBadge`](badge.md) for a small number beside a name.

## How it is made

`StreamlineStat(…)`

- `required String label`: What it counts, printed above in capitals.
- `required String value`: The figure, lit behind an instrument's glass; a unit after it is set smaller. Too wide for its tile, it steps down to fit.
- `String? change`: How much it moved, unsigned.
- `StreamlineStatTrend? trend`: Which way it moved: up, down or flat; up and down bring an arrow.
- `bool increaseIsPositive = true`: Whether a rise is good news: it picks the change's ink, jade for good and red for bad.
- `String? comparison`: What it moved against ("vs last week").
- `String? footnote`: A note under it.
- `List<double>? history`: Its recent values, oldest first, traced in ink under it.
- `String? historySummary`: What the trace says, for a screen reader.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:streamline_ui/streamline_ui.dart';

// Three tiles in a row: a figure too wide for its tile's window is set
// smaller to fit.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(
          child: StreamlineStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: StreamlineStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: StreamlineStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: StreamlineStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: StreamlineStat(
            label: 'Focus time',
            value: '15h 45m',
            comparison: 'this week',
          ),
        ),
      ],
    ),
  );
}
```
