# Stat tile: `PixelStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`PixelLineChart`](line-chart.md) for how a figure came about.
- [`PixelDescriptionList`](description-list.md) for many facts of one thing.
- [`PixelBadge`](badge.md) for a small number beside a name.

## How it is made

`PixelStat(…)`

- `required String label`: What the figure is ("Revenue"); a screen reader hears it as the name.
- `required String value`: The figure as it is read ("$12,400").
- `String? change`: How much it moved, without a sign ("12%").
- `PixelStatTrend? trend`: Which way it went: up, down or flat.
- `bool increaseIsPositive = true`: Whether a rise is good; false where lower is better.
- `String? comparison`: What it is measured against ("vs last month").
- `String? footnote`: A line under it ("Updated 5 min ago").
- `List<double>? history`: Earlier values, drawn as a sparkline and heard as historySummary.
- `String? historySummary`: The history in words, for a screen reader ("rising for five days").

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Three tiles in a row: a figure steps down a whole size where its tile is
// too narrow for it.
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
          child: PixelStat(
            label: 'Revenue',
            value: r'$12,400',
            change: '12%',
            trend: PixelStatTrend.up,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PixelStat(
            label: 'Refunds',
            value: r'$310',
            change: '25%',
            trend: PixelStatTrend.down,
            increaseIsPositive: false,
            comparison: 'vs last month',
          ),
        ),
        Expanded(
          child: PixelStat(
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
