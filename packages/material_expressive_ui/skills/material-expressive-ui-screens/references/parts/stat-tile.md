# Stat tile: `ExpressiveStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`ExpressiveLineChart`](line-chart.md) for how a figure came about.
- [`ExpressiveDescriptionList`](description-list.md) for many facts of one thing.
- [`ExpressiveBadge`](badge.md) for a small number beside a name.

## How it is made

`ExpressiveStat(…)`

- `required Widget label`: What the number is.
- `required num value`: The number.
- `String Function(num)? format`: Writes the number; in the user's language when null.
- `int fractionDigits = 0`: The number of decimals.
- `Widget? supporting`: A line below the number, such as what it is compared with.
- `ExpressiveTrend? trend`: Whether it went up, went down or stayed the same.
- `Widget? icon`: An icon before the label.
- `ExpressiveStatSize size = ExpressiveStatSize.medium`: The size of the number.
- `bool emphasized = false`: Whether the number stands out, with heavier letters.
- `CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.start`: How the lines are aligned.
- `String? unit`: The unit after the number, with its space, such as `' h'`.
- `String? change`: How much it changed, without a sign, such as `'12%'`.
- `bool increaseIsPositive = true`: Whether more is good; false for costs or errors.
- `String? footnote`: A note below it.
- `List<double>? history`: The earlier values, with the oldest first, for a small chart.
- `String? historySummary`: A sentence about the `history`, for a screen reader.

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
