# Table: `BacklitTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`BacklitDataTable`](data-table.md) for rows people sort.
- [`BacklitDescriptionList`](description-list.md) for the facts of one item.
- [`BacklitListTile`](list-row.md) for items with one or two facts.

## How it is made

`BacklitTable(…)`

- `required List<BacklitTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows, a widget for each column.
- `bool striped = false`: Whether every other row is tinted.
- `String? semanticLabel`: What a screen reader calls the table.

## Its pieces

`BacklitTableColumn(…)`

- `required Widget label`: Its heading.
- `bool numeric = false`: Whether it holds figures, which stand at its end, one under the other.
- `double flex = 1`: Its share of the room that is left once every column has what its words need.

Used with it: [`BacklitButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitTable(
            semanticLabel: 'Costs',
            columns: const [
              BacklitTableColumn(label: Text('Item')),
              BacklitTableColumn(label: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          // In line with the rows' words.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: BacklitButton(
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
