# Stat tile: `CyberdeckStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`CyberdeckLineChart`](line-chart.md) for how a figure came about.
- [`CyberdeckDescriptionList`](description-list.md) for many facts of one thing.
- [`CyberdeckBadge`](badge.md) for a small number beside a name.

## How it is made

`CyberdeckStat(…)`

- `required String label`: What the figure is: Revenue, Refunds, Focus time this week.
- `required String value`: The figure, written: $12,400.
- `List<RawStatValuePart>? valueParts`: The figure as runs, its units set smaller on the same baseline: 15h 45m.
- `String? change`: How much it moved, without a sign: 12%. The tile draws the sign; the tag's mark and colour say good or bad news.
- `RawStatTrend? trend`: Which way it moved: up, down or flat.
- `bool increaseIsPositive = true`: Whether a rise is good; false for Refunds, so its fall shows as good.
- `String? comparison`: The period it is compared with: vs last month.
- `List<double>? history`: Recent values, drawn small under the figure; the tile says the figure, not the history.
- `String? historySummary`: The history's gist for a screen reader: Rising over six months.
- `String? footnote`: A line at the bottom, such as "Updated 5 min ago".
- `bool hero = false`: The screen's lead figure: the hero card, its heavier line and hazard strip.
- `VoidCallback? onPressed`: Called when the card is pressed; null for a card that can't be.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    CyberdeckStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    CyberdeckStat(
      label: 'Refunds',
      value: '6',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    CyberdeckStat(
      label: 'Focus time this week',
      value: '15h 45m',
      valueParts: [
        RawStatValuePart('15'),
        RawStatValuePart.unit('h'),
        RawStatValuePart(' 45'),
        RawStatValuePart.unit('m'),
      ],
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
            : RawStatGroup(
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
