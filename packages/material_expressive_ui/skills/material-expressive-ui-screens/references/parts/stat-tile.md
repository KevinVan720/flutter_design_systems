# Stat tile: `ExpressiveStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) for how a figure came about.
- [`ExpressiveDescriptionList`](description-list.md) for many facts of one thing.
- [`ExpressiveBadge`](badge.md) for a small number beside a name.

## How it is made

`ExpressiveStat(…)`

- `required Widget label`: What the figure is, as a widget.
- `required num value`: The figure, as a number.
- `String Function(num)? format`: Writes the figure ("$12,400"); null, the number in the reader's digits.
- `int fractionDigits = 0`: The decimals the number is rounded to.
- `Widget? supporting`: What it is measured against ("vs last month").
- `ExpressiveTrend? trend`: Which way it moved: up, down or flat.
- `Widget? icon`: A glyph before `label`.
- `ExpressiveStatSize size = ExpressiveStatSize.medium`: The number's size.
- `bool emphasized = false`: Whether the number is set in the emphasized style.
- `CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start`: How the lines align: start, or centred in a dial or a tile.
- `String? unit`: A unit set smaller after the figure (" h").
- `String? change`: How much it moved, without a sign ("12%").
- `bool increaseIsPositive = true`: Whether a rise is good; false where lower is better (refunds, errors).
- `String? footnote`: A line under it ("Updated 5 min ago").
- `List<double>? history`: Earlier values, drawn as a sparkline and heard as historySummary.
- `String? historySummary`: `history` in one phrase (`'rising for 6 weeks'`), heard in place of the sparkline.

## Its pieces

`ExpressiveStatSize`: `small`, `medium`, `large`

`ExpressiveTrend`: `up`, `down`, `flat`

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. Side by side the tiles are equally high and their numbers have one size; where there is no room, they go under each other.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static final _stats = [
    ExpressiveStat(
      label: const Text('Revenue'),
      value: 12400,
      format: (_) => r'$12,400',
      change: '12%',
      trend: ExpressiveTrend.up,
      supporting: const Text('vs last month'),
    ),
    ExpressiveStat(
      label: const Text('Refunds'),
      value: 310,
      format: (_) => r'$310',
      change: '25%',
      trend: ExpressiveTrend.down,
      increaseIsPositive: false,
      supporting: const Text('vs last month'),
    ),
    ExpressiveStat(
      label: const Text('Focus time'),
      value: 15.5,
      fractionDigits: 1,
      unit: ' h',
      supporting: const Text('this week'),
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? Column(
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
