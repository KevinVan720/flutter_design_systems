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
- `String? historySummary`: What the line chart shows, for a screen reader, such as "rising all week"; null says nothing.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: The number for a screen reader.
- `List<RawStatValuePart>? valueParts`: The number in pieces, so that its units can be smaller, such as `[RawStatValuePart('15'), RawStatValuePart.unit('h')]`; null shows `value`.

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:sketch_ui/sketch_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    SketchStat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      change: '12%',
      trend: RawStatTrend.up,
      note: Text('vs last month'),
    ),
    SketchStat(
      label: Text('Refunds'),
      value: Text(r'$310'),
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      note: Text('vs last month'),
    ),
    SketchStat(
      label: Text('Focus time'),
      value: Text('15h 45m'),
      note: Text('this week'),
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
