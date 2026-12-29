# Stat tile: `CarbonStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`CarbonLineChart`](line-chart.md) for how a figure came about.
- [`CarbonDescriptionList`](description-list.md) for many facts of one thing.
- [`CarbonBadge`](badge.md) for a small number beside a name.

## How it is made

`CarbonStat(…)`

- `required Widget value`: The figure: a Text ($12,400); units smaller in a Text.rich (15h 45m).
- `required Widget label`: What the figure is: a Text (Revenue, Refunds, Focus time this week).
- `Widget? note`: A line under all.
- `String? semanticLabel`: The name a screen reader hears when label is not a Text.
- `String? semanticValue`: The figure a screen reader hears when value is not a Text.
- `String? change`: How much it moved, without a sign: 12%. The card draws the sign and Carbon's arrow.
- `RawStatTrend? trend`: Which way it moved: up, down or flat.
- `bool increaseIsPositive = true`: Whether a rise is good; false for Refunds, so its fall shows in support-success.
- `String? comparison`: The period it is compared with: vs last month.
- `List<double>? history`: Recent values, drawn as a sparkline under the change; the card says the figure, not the history.
- `String? historySummary`: The history's gist for a screen reader: Rising over six months.
- `VoidCallback? onPressed`: Makes the card a clickable tile.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:carbon_ui/carbon_ui.dart';

// Units set smaller than the figure, on its baseline.
const _unit = TextStyle(fontSize: 20);

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    CarbonStat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
      history: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
      historySummary: 'Rising over six months',
    ),
    CarbonStat(
      label: Text('Refunds'),
      value: Text('6'),
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    CarbonStat(
      label: Text('Focus time this week'),
      value: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '15'),
            TextSpan(text: 'h', style: _unit),
            TextSpan(text: ' 45'),
            TextSpan(text: 'm', style: _unit),
          ],
        ),
      ),
      comparison: 'Goal 20h',
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        // A row of tiles on one baseline where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(height: 12),
                    tile,
                  ],
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  for (final (i, tile) in _tiles.indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: tile),
                  ],
                ],
              ),
      ),
    ),
  );
}
```
