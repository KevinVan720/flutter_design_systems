# Stat tile: `SpectrumStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`SpectrumLineChart`](line-chart.md) for how a figure came about.
- [`SpectrumLabeledValue`](description-list.md) for many facts of one thing.
- [`SpectrumNotificationBadge`](badge.md) for a small number beside a name.

## How it is made

`SpectrumStat(…)`

- `required String label`: What the figure counts, such as Revenue.
- `required String value`: The figure, as text.
- `String? change`: How much it changed, as text without a plus or minus sign.
- `SpectrumStatTrend? trend`: Whether it went up or down, or stayed the same.
- `bool increaseIsPositive = true`: Whether going up is good. When false, a rise is red and a fall is green.
- `String? comparison`: What the change is measured against, such as "vs last week".
- `String? footnote`: A note under the figure.
- `List<double>? history`: Earlier values, oldest first, drawn as a small line.
- `String? historySummary`: What that line shows, for a screen reader.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      SpectrumStat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: SpectrumStatTrend.up,
        comparison: 'vs last month',
      ),
      SpectrumStat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: SpectrumStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      SpectrumStat(
        label: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}
```
