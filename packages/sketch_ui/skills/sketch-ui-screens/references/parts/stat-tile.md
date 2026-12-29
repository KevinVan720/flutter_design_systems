# Stat tile: `SketchStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`SketchLineChart`](line-chart.md) for how a figure came about.
- [`SketchDescriptionList`](description-list.md) for many facts of one thing.
- [`SketchBadge`](badge.md) for a small number beside a name.

## How it is made

`SketchStat(…)`

- `required Widget value`: The figure, as a widget.
- `required Widget label`: What the figure is, as a widget.
- `Widget? note`: What it is measured against ("vs last month").
- `String? change`: How much it moved, without a sign ("12%").
- `RawStatTrend? trend`: Which way it moved: RawStatTrend.up, down or flat.
- `bool increaseIsPositive = true`: Whether a rise is good; false where lower is better (refunds, errors).
- `String? footnote`: A line under it ("Updated 5 min ago").
- `List<double>? history`: Earlier values, drawn as a sparkline and heard as historySummary.
- `String? historySummary`: What a screen reader hears for `history` ("rising all week"); null leaves the line unsaid.
- `String? semanticLabel`: The figure's name for a screen reader, when `label` is not a `Text`.
- `String? semanticValue`: The figure as a screen reader says it, when `value` is not a `Text`.
- `List<RawStatValuePart>? valueParts`: The figure in runs of numbers and units, drawn in place of `value`: `[RawStatValuePart('15'), RawStatValuePart.unit('h')]`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:sketch_ui/sketch_ui.dart';

// Three tiles on one baseline: a row lines the figures up even where a name
// wraps.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 640),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 16,
      children: [
        Expanded(
          child: SketchStat(
            label: Text('Revenue'),
            value: Text(r'$12,400'),
            change: '12%',
            trend: RawStatTrend.up,
            note: Text('vs last month'),
          ),
        ),
        Expanded(
          child: SketchStat(
            label: Text('Refunds'),
            value: Text(r'$310'),
            change: '25%',
            trend: RawStatTrend.down,
            increaseIsPositive: false,
            note: Text('vs last month'),
          ),
        ),
        Expanded(
          child: SketchStat(
            label: Text('Focus time'),
            value: Text('15h 45m'),
            note: Text('this week'),
          ),
        ),
      ],
    ),
  );
}
```
