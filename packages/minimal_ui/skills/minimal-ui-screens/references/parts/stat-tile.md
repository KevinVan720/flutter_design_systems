# Stat tile: `MinimalStat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`MinimalLineChart`](line-chart.md) for how a figure came about.
- [`MinimalDescriptionList`](description-list.md) for many facts of one thing.
- [`MinimalBadge`](badge.md) for a small number beside a name.

## How it is made

`MinimalStat(…)`

- `required String label`: What the figure is ("Revenue"); a screen reader hears it as the name.
- `required String value`: The figure as it is read ("$12,400").
- `String? delta`: How much it moved, without a sign ("12%").
- `bool deltaUp = true`: Whether it went up.
- `bool? deltaGood`: Whether the move is good; null, a rise is good. True for a fall where lower is better.
- `String? detail`: What it is measured against ("vs last month").
- `Widget? icon`: A glyph at the label's end, on a tile.
- `MinimalTone? tone`: Colours the value in a tone; null keeps the foreground.
- `List<double>? spark`: A series drawn as a sparkline under the figure, in the delta's colour.
- `List<RawStatValuePart>? valueParts`: The figure as runs of digits and units, so the units are set smaller ("15", "h", " 45", "m").
- `String? footnote`: A line under it ("Updated 5 min ago").
- `String? historySummary`: `spark` in one phrase (`rising for 6 weeks`), heard in place of the sparkline, which a screen reader skips.
- `bool large = false`: Prints a tile's value at the giant step, for the one figure a screen leads with.
- `double weight = 1`: The cell's share of a `MinimalStatRow.joined` row's width (the cell with a sparkline usually takes 1.3).
- `bool selected = false`: Whether this cell is a joined row's current filter: a 2 px foot in colour under a label in colour, announced as selected.
- `VoidCallback? onPressed`: Makes the figure a control (opens its breakdown, filters a list to it); null leaves it a figure.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`MinimalTone`: `neutral`, `primary`, `success`, `warning`, `destructive`

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          child: MinimalStat(
            label: 'Revenue',
            value: r'$12,400',
            delta: '12%',
            detail: 'vs last month',
          ),
        ),
        Expanded(
          child: MinimalStat(
            label: 'Refunds',
            value: r'$310',
            delta: '25%',
            deltaUp: false,
            deltaGood: true,
            detail: 'vs last month',
          ),
        ),
        Expanded(
          child: MinimalStat(
            label: 'Focus time',
            value: '15h 45m',
            valueParts: [
              RawStatValuePart('15'),
              RawStatValuePart.unit('h'),
              RawStatValuePart(' 45'),
              RawStatValuePart.unit('m'),
            ],
            detail: 'this week',
          ),
        ),
      ],
    ),
  );
}
```
