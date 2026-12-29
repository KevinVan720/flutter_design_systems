# Table: `OneTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`OneDataTable`](data-table.md) for rows people sort.
- [`OneDescriptionList`](description-list.md) for the facts of one item.
- [`OneListTile`](list-row.md) for items with one or two facts.

## How it is made

`OneTable(…)`

- `required List<OneTableColumn> columns`: The columns. Each `OneTableColumn` has a label.
- `required List<List<Widget>> rows`: The rows, with one widget for each column.
- `bool striped = false`: Whether every second row has a background of its own.
- `String? semanticLabel`: The name of the table, for a screen reader.

## Its pieces

`OneTableColumn(…)`

- `required Widget label`: Its heading.
- `bool numeric = false`: Whether it holds figures, which stand at its end, one under the other.
- `double flex = 1`: Its share of the room that is left once every column has what its words need.

Used with it: [`OneButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneTable(
            semanticLabel: 'Costs',
            columns: const [
              OneTableColumn(label: Text('Item')),
              OneTableColumn(label: Text('Cost'), numeric: true),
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
            child: OneButton(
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
