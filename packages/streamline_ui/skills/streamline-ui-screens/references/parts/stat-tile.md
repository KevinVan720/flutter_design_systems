# Stat tile: `StreamlineStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`StreamlineLineChart`](line-chart.md) for how a figure came about.
- [`StreamlineDescriptionList`](description-list.md) for many facts of one thing.
- [`StreamlineBadge`](badge.md) for a small number beside a name.

## How it is made

`StreamlineStat(…)`

- `required String label`: The label.
- `required String value`: The number, as text.
- `String? change`: How much it changed, as text without a sign.
- `StreamlineStatTrend? trend`: Whether it went up, went down or stayed.
- `bool increaseIsPositive = true`: Whether a rise is good, as for seats sold, or bad, as for minutes late.
- `String? comparison`: What the change is compared with, as "vs last week".
- `String? footnote`: A note below it.
- `List<double>? history`: The past values, the oldest first, drawn as a line below it.
- `String? historySummary`: What the line shows, for a screen reader.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:streamline_ui/streamline_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    StreamlineStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: StreamlineStatTrend.up,
      comparison: 'vs last month',
    ),
    StreamlineStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: StreamlineStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    StreamlineStat(
      label: 'Focus time',
      value: '15h 45m',
      comparison: 'this week',
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _stats,
              )
            : StreamlineStatGroup(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final stat in _stats) Expanded(child: stat),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}
```
