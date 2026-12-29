# Stat tile: `BacklitStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`BacklitLineChart`](line-chart.md) for how a figure came about.
- [`BacklitDescriptionList`](description-list.md) for many facts of one thing.
- [`BacklitBadge`](badge.md) for a small number beside a name.

## How it is made

`BacklitStat(…)`

- `required String label`: What it counts.
- `required String value`: The figure, as words.
- `String? change`: How much it moved, as words, unsigned.
- `BacklitStatTrend? trend`: Which way it moved.
- `bool increaseIsPositive = true`: Whether a rise is good news (time billed) or bad (time lost).
- `String? comparison`: What it moved against ("vs last week").
- `String? footnote`: A note under it.
- `List<double>? history`: Its recent values, oldest first, drawn as a line.
- `String? historySummary`: What the line says, for a screen reader.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    BacklitStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: BacklitStatTrend.up,
      comparison: 'vs last month',
    ),
    BacklitStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: BacklitStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    BacklitStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: LayoutBuilder(
        // A row of tiles where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 28,
                children: _tiles,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [for (final tile in _tiles) Expanded(child: tile)],
              ),
      ),
    ),
  );
}
```
