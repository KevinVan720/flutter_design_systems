# Table: `HologramTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`HologramDataTable`](data-table.md) for rows people sort.
- [`HologramDescriptionList`](description-list.md) for the facts of one item.
- [`HologramListRow`](list-row.md) for items with one or two facts.

## How it is made

`HologramTable(…)`

- `required List<HologramTableColumn> columns`: The columns, each a `HologramTableColumn`: its name, its share of the width and whether its cells are figures.
- `required List<List<Widget>> rows`: The rows: a cell for each column.
- `bool striped = false`: Whether every second row stands on a faint plane of light.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`HologramTableColumn(label, …)`

- `String label`: Its name, in the header.
- `int flex = 1`: Its share of the width.
- `bool numeric = false`: Whether its cells are figures: set at the end, in figures of one width.

Used with it: [`HologramButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});

  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HologramTable(
            semanticLabel: 'Costs',
            columns: const [
              HologramTableColumn('Item'),
              HologramTableColumn('Cost', numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
