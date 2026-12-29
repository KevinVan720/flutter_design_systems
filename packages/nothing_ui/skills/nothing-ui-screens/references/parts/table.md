# Table: `NothingTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`NothingDataTable`](data-table.md) for rows people sort.
- [`NothingDescriptionList`](description-list.md) for the facts of one item.
- [`NothingListTile`](list-row.md) for items with one or two facts.

## How it is made

`NothingTable(…)`

- `required List<NothingTableColumn> columns`: The columns. Each `NothingTableColumn` has a label.
- `required List<List<Widget>> rows`: The rows, with one widget for each column.
- `bool striped = false`: Whether every second row has a background of its own.
- `String? semanticLabel`: The name of the table, for a screen reader.

## Its pieces

`NothingTableColumn(…)`

- `required Widget label`: Its heading.
- `bool numeric = false`: Whether it holds figures, which stand at its end, one under the other.
- `double flex = 1`: Its share of the room that is left once every column has what its words need.

Used with it: [`NothingButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingTable(
            semanticLabel: 'Costs',
            columns: const [
              NothingTableColumn(label: Text('Item')),
              NothingTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          // Lines up with the text of the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: NothingButton(
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
              child: Text(doubleOrder ? 'One order' : 'Two orders'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
