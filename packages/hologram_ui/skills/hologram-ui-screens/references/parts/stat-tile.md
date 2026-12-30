# Stat tile: `HologramStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`HologramLineChart`](line-chart.md) for how a figure came about.
- [`HologramDescriptionList`](description-list.md) for many facts of one thing.
- [`HologramBadge`](badge.md) for a small number beside a name.

## How it is made

`HologramStat(…)`

- `required String label`: What the figure measures.
- `required String value`: The figure, as written.
- `String? change`: How far it moved ("8%"), with `trend`.
- `HologramStatTrend? trend`: Which way it moved; needed with `change`.
- `bool increaseIsPositive = true`: Whether a rise is good news; false for costs and errors.
- `String? comparison`: What the change is against ("vs last week").
- `String? footnote`: Small print under it.
- `List<double>? history`: Its past values, oldest first, drawn as a sparkline.
- `String? historySummary`: The history in words, for a screen reader ("rising for five days").
- `VoidCallback? onPressed`: Called on a tap: the tile opens what it sums up. Null, not a target.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:hologram_ui/hologram_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    HologramStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: HologramStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    HologramStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: HologramStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    HologramStat(
      label: 'Focus time this week',
      value: '15h 45m',
      comparison: 'Goal 20h',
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
            : HologramStatGroup(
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
