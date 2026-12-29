# Stat tile: `Fluent2Stat`

A stat tile shows one figure with its name, and often its change.

**Use it** for the few figures people open a page for.

**Use instead:**

- [`Fluent2LineChart`](line-chart.md) for how a figure came about.
- [`Fluent2DescriptionList`](description-list.md) for many facts of one thing.
- [`Fluent2Badge`](badge.md) for a small number beside a name.

## How it is made

`Fluent2Stat(…)`

- `required Widget label`: What the figure is: Revenue, Refunds, Focus time this week; a Text is what a screen reader names it.
- `required Widget value`: The figure, written: $12,400. It shrinks to fit a narrow tile, its baseline with it.
- `Widget? unit`: A unit after the figure, set smaller in body1: h, GB.
- `Fluent2StatDelta? delta`: The change: its words with their sign (+12%), up or down, and whether that is good (good: true for Refunds' fall). A tint badge in success's green or danger's red with its arrow; a screen reader hears up or down.
- `Widget? caption`: A quiet line under the figure: vs last month, Goal 20 h.
- `Widget? icon`: A glyph before the label, in the brand.
- `List<double>? trend`: Recent values, drawn as a sparkline at the foot; the tile says the figure, not the trend.
- `Fluent2StatSize size = Fluent2StatSize.medium`: medium (title1) for a tile in a row, large (largeTitle) for the one lead figure of a view.
- `bool framed = true`: Draw the card round it.
- `VoidCallback? onPressed`: Opens what it counts: the card is a button that says the same sentence.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2StatDelta(text, …)`

- `String text`: The change's words, such as "+12% vs last week".
- `Widget? child`: `text` as a widget of the app's own, drawn in its place; `text` still names it (for a screen reader, search and type-ahead).
- `bool up = true`: Whether the figure went up.
- `bool? good`: Whether the change is good; null takes up as good.

`Fluent2StatSize`: `medium`, `large`

## Read the week's figures

Three tiles. Revenue rose 12% on last month, a good change. Refunds fell 25%: a fall is good for refunds, so the tile shows it as good too. Focus time writes its units smaller beside the figure. The figures share one baseline even where a name wraps.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    Fluent2Stat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      delta: Fluent2StatDelta('+12%'),
      caption: Text('vs last month'),
      trend: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
    ),
    Fluent2Stat(
      label: Text('Refunds'),
      value: Text('6'),
      // Fewer refunds are good news.
      delta: Fluent2StatDelta('-25%', up: false, good: true),
      caption: Text('vs last month'),
    ),
    Fluent2Stat(
      label: Text('Focus time this week'),
      value: Text('15.75'),
      unit: Text('h'),
      caption: Text('Goal 20 h'),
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
