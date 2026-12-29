# Table: `WeTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`WeDataTable`](data-table.md) for rows people sort.
- [`WeDescriptionList`](description-list.md) for the facts of one item.
- [`WeListTile`](list-row.md) for items with one or two facts.

## How it is made

`WeTable(…)`

- `required List<WeTableColumn> columns`: The columns, in reading order.
- `required List<List<Widget>> rows`: The rows, from the top, each with a cell for every column.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`WeTableColumn(…)`

- `required Widget label`: Its heading.
- `bool numeric = false`: Whether it holds figures, which stand at its end, one under the other.
- `double flex = 1`: Its share of the room that is left once every column has what its words need.

Used with it: [`WeButton`](button.md), [`WeListGroup`](grouped-list.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        children: [
          WeListGroup(
            children: [
              WeTable(
                semanticLabel: 'Costs',
                columns: const [
                  WeTableColumn(label: Text('Item')),
                  WeTableColumn(label: Text('Cost'), numeric: true),
                ],
                rows: [
                  [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
                  [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          WeButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
